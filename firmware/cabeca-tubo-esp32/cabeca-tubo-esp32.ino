/*
 * Light — Cabeça do tubo, placa única ESP32-S3 (Waveshare ESP32-S3-Zero)
 *
 * Uma placa faz tudo: padrões no tubo WS2812B de 4 m (200 LEDs) pela saída
 * XLR (1=GND, 2=+5V, 3=DATA), microfone MAX4466 (nível + batida), botão e
 * página web pelo Wi-Fi da própria placa. Substitui Pro Micro + ESP-01S + S09.
 *
 *  - Sem rede salva: cria o Wi-Fi "Light-Tubo" (senha "luz12345") em
 *    http://192.168.4.1. Na rede de casa: http://light.local ou o IP.
 *  - Botão: clique = próximo padrão · segurar = liga/desliga.
 *  - USB (Serial Monitor 115200) aceita os comandos de texto (n, m6, b80, ?).
 *
 * Arduino IDE: pacote "esp32" (Espressif) 3.x, placa "ESP32S3 Dev Module",
 * USB CDC On Boot: Enabled. Biblioteca: FastLED.
 * Guia: docs/24-CABECA-TUBO.md
 */

#include <FastLED.h>
#include <WiFi.h>
#include <WebServer.h>
#include <ESPmDNS.h>
#include <Preferences.h>

// ============================================================================
// Pinos (lados da placa; troque aqui se usar outra placa ESP32)
// ============================================================================

#define LED_PIN       4          // DATA → XLR pino 3
#define MIC_PIN       1          // OUT do MAX4466 (precisa ser ADC1: GPIO1–10)
#define BUTTON_PIN    5          // botão → GND (pull-up interno)
#define ONBOARD_LED   21         // LED RGB da própria placa (fica apagado)

#define NUM_LEDS      200        // 4 m × 50 LED/m
#define LED_TYPE      WS2812B
#define COLOR_ORDER   GRB        // se vermelho/verde trocados: RGB

// 1 = fonte SMPS 5 V 10 A ligada no pino 5V da placa (padrão)
// 0 = só o USB da placa (teste na bancada, tubo bem fraco)
#define POWER_FROM_SUPPLY 1
// 1 = há um par de fios grossos levando 5 V/GND da fonte direto à ponta
//     final do tubo (injeção). Libera mais corrente sem passar tudo no XLR.
#define TUBE_END_INJECTION 0

#if POWER_FROM_SUPPLY && TUBE_END_INJECTION
  #define MAX_MILLIAMPS 8000     // fonte 10 A com folga de 20 %
#elif POWER_FROM_SUPPLY
  #define MAX_MILLIAMPS 4000     // limite do contato/cabo XLR barato
#else
  #define MAX_MILLIAMPS 300      // sobra p/ a placa e o Wi-Fi no USB
#endif

#define FRAME_MS        10       // ~100 fps alvo
#define SAVE_DELAY_MS   3000     // grava a configuração 3 s após a última mudança
#define LONG_PRESS_MS   800

// Wi-Fi padrão (opcional). Pode deixar vazio e configurar pela página.
const char* DEFAULT_SSID = "";
const char* DEFAULT_PASS = "";
const char* AP_SSID  = "Light-Tubo";
const char* AP_PASS  = "luz12345";       // mínimo 8 caracteres
const char* HOSTNAME = "light";
const uint32_t STA_TIMEOUT_MS = 15000;

// ============================================================================
// Estado
// ============================================================================

enum Mode : uint8_t {
  MODE_SOLID = 0,
  MODE_RAINBOW,
  MODE_CHASE,
  MODE_WAVE,
  MODE_TWINKLE,
  MODE_FIRE,
  MODE_VU,           // áudio: barra do centro para as pontas
  MODE_BEAT_PULSE,   // áudio: flash + troca de cor na batida
  MODE_BEAT_COMETS,  // áudio: cometa lançado a cada batida
  MODE_AUDIO_RAINBOW,// áudio: arco-íris com brilho pelo volume
  MODE_COUNT
};

struct Settings {
  uint8_t magic;
  uint8_t on;
  uint8_t mode;
  uint8_t bri;      // brilho geral
  uint8_t hue;      // cor base
  uint8_t sat;      // saturação (0 = branco)
  uint8_t speed;    // velocidade dos efeitos
  uint8_t sens;     // sensibilidade do microfone
  uint8_t autoCycle;// troca de padrão sozinho
};

#define SETTINGS_MAGIC 0xA8

Settings cfg = { SETTINGS_MAGIC, 1, MODE_WAVE, 160, 160, 255, 100, 128, 0 };

CRGB leds[NUM_LEDS];
uint8_t heat[NUM_LEDS];

Preferences prefs;
WebServer server(80);
bool apMode = false;
String staSsid, staPass;

bool     dirty = false;
uint32_t lastChangeMs = 0;
uint32_t lastFrameMs = 0;
uint32_t animPos = 0;       // posição de animação (8.8 fixo)
uint16_t lastHead = 0;

// ============================================================================
// Áudio
// ============================================================================

float    envFast = 0;       // envelope rápido (pico-a-pico)
float    envSlow = 0;       // média lenta (referência de batida)
float    envPeak = 60;      // pico com decaimento (ganho automático)
float    noiseFloor = 8;    // ruído de fundo
uint8_t  level = 0;         // 0–255
bool     beat = false;      // verdadeiro só no frame da batida
uint32_t lastBeatMs = 0;
uint16_t beatCount = 0;

void sampleMic() {
  int mn = 4095, mx = 0;
  for (uint8_t i = 0; i < 64; i++) {   // ~3 ms de janela
    int v = analogRead(MIC_PIN);
    if (v < mn) mn = v;
    if (v > mx) mx = v;
  }
  // ADC do ESP32 é 12 bits (0–4095) e o mic vai em 3,3 V: /4 deixa a escala
  // parecida com a do Pro Micro (10 bits), para os limiares valerem igual.
  float p2p = (float)(mx - mn) / 4.0f;

  envFast = (p2p > envFast) ? p2p : envFast * 0.75f + p2p * 0.25f;
  envSlow = envSlow * 0.97f + envFast * 0.03f;

  // Ruído de fundo: segue rápido para baixo, devagar para cima
  if (p2p < noiseFloor) noiseFloor = noiseFloor * 0.9f + p2p * 0.1f;
  else                  noiseFloor = noiseFloor * 0.9995f + p2p * 0.0005f;

  // Ganho automático: pico desce devagar
  envPeak = (envFast > envPeak) ? envFast : envPeak * 0.998f;
  float minSpan = 30.0f - cfg.sens * 0.1f;       // sens alta = reage a sons baixos
  if (envPeak < noiseFloor + minSpan) envPeak = noiseFloor + minSpan;

  float lv = (envFast - noiseFloor) / (envPeak - noiseFloor);
  if (lv < 0) lv = 0;
  if (lv > 1) lv = 1;
  level = (uint8_t)(lv * 255);

  // Batida: envelope rápido bem acima da média lenta
  float ratio = 1.9f - cfg.sens * (0.7f / 255.0f);  // 1,9 (pouco sensível) → 1,2
  uint32_t now = millis();
  beat = false;
  if (envFast > envSlow * ratio && envFast > noiseFloor + minSpan * 0.5f &&
      now - lastBeatMs > 180) {
    beat = true;
    lastBeatMs = now;
    beatCount++;
  }
}

// ============================================================================
// Efeitos
// ============================================================================

void renderSolid() {
  fill_solid(leds, NUM_LEDS, CHSV(cfg.hue, cfg.sat, 255));
}

void renderRainbow() {
  fill_rainbow(leds, NUM_LEDS, (uint8_t)(animPos >> 8), 2);
}

void renderChase() {
  fadeToBlackBy(leds, NUM_LEDS, 24 + cfg.speed / 8);
  uint16_t head = (animPos >> 7) % NUM_LEDS;
  // preenche o caminho percorrido desde o último frame (velocidades altas)
  uint16_t p = lastHead;
  for (uint8_t guard = 0; guard < 32 && p != head; guard++) {
    p = (p + 1) % NUM_LEDS;
    leds[p] = CHSV(cfg.hue, cfg.sat, 255);
  }
  leds[head] = CHSV(cfg.hue, cfg.sat, 255);
  lastHead = head;
}

void renderWave() {
  // Manchas de larguras diferentes deslizando: soma de duas ondas
  uint16_t p = animPos >> 6;
  for (uint16_t i = 0; i < NUM_LEDS; i++) {
    uint8_t a = sin8(i * 7 - p);
    uint8_t b = sin8(i * 3 + p / 3);
    uint8_t v = scale8(a, b);
    leds[i] = CHSV(cfg.hue + i / 6, cfg.sat, scale8(v, v));
  }
}

void renderTwinkle() {
  fadeToBlackBy(leds, NUM_LEDS, 12);
  uint8_t chances = 1 + cfg.speed / 40;
  for (uint8_t c = 0; c < chances; c++) {
    if (random8() < 90) {
      uint16_t i = random16(NUM_LEDS);
      leds[i] = CHSV(cfg.hue + random8(40), cfg.sat, 255);
    }
  }
}

void renderFire() {
  // Fire2012 (Mark Kriegsman), adaptado ao tubo inteiro
  uint8_t cooling  = 40 + (255 - cfg.speed) / 4;
  uint8_t sparking = 60 + cfg.speed / 2;
  for (uint16_t i = 0; i < NUM_LEDS; i++)
    heat[i] = qsub8(heat[i], random8(0, ((cooling * 10) / NUM_LEDS) + 2));
  for (uint16_t k = NUM_LEDS - 1; k >= 2; k--)
    heat[k] = (heat[k - 1] + heat[k - 2] + heat[k - 2]) / 3;
  if (random8() < sparking) {
    uint8_t y = random8(7);
    heat[y] = qadd8(heat[y], random8(160, 255));
  }
  for (uint16_t j = 0; j < NUM_LEDS; j++)
    leds[j] = HeatColor(heat[j]);
}

uint16_t vuPeak = 0;
void renderVU() {
  const uint16_t half = NUM_LEDS / 2;
  uint16_t len = ((uint16_t)level * half) / 255;
  if (len > vuPeak) vuPeak = len;
  else if (vuPeak > 0 && (millis() & 3) == 0) vuPeak--;

  fadeToBlackBy(leds, NUM_LEDS, 80);
  for (uint16_t i = 0; i < len; i++) {
    // do verde (centro) ao vermelho (pontas), deslocado pela cor base
    uint8_t h = cfg.hue + 96 - (uint8_t)((i * 96) / half);
    CRGB c = CHSV(h, cfg.sat, 255);
    leds[half + i] = c;
    leds[half - 1 - i] = c;
  }
  if (vuPeak > 0 && vuPeak < half) {
    leds[half + vuPeak] = CRGB::White;
    leds[half - 1 - vuPeak] = CRGB::White;
  }
}

uint8_t pulseBri = 0;
uint8_t pulseHue = 0;
void renderBeatPulse() {
  if (beat) {
    pulseBri = 255;
    pulseHue += 24 + random8(16);
  }
  pulseBri = scale8(pulseBri, 240 - cfg.speed / 8);
  uint8_t floorBri = level / 4;
  uint8_t b = pulseBri > floorBri ? pulseBri : floorBri;
  fill_solid(leds, NUM_LEDS, CHSV(cfg.hue + pulseHue, cfg.sat, b));
}

#define MAX_COMETS 6
struct Comet { uint16_t pos; uint8_t hue; bool alive; };
Comet comets[MAX_COMETS];
void renderBeatComets() {
  if (beat) {
    for (uint8_t c = 0; c < MAX_COMETS; c++) {
      if (!comets[c].alive) {
        comets[c].pos = 0;
        comets[c].hue = cfg.hue + random8(64);
        comets[c].alive = true;
        break;
      }
    }
  }
  fadeToBlackBy(leds, NUM_LEDS, 40);
  uint16_t step = 128 + cfg.speed * 3;   // 8.8 pixels por frame
  for (uint8_t c = 0; c < MAX_COMETS; c++) {
    if (!comets[c].alive) continue;
    uint16_t from = comets[c].pos >> 8;
    comets[c].pos += step;
    uint16_t to = comets[c].pos >> 8;
    if (to >= NUM_LEDS) { comets[c].alive = false; continue; }
    for (uint16_t i = from; i <= to; i++)
      leds[i] += CHSV(comets[c].hue, cfg.sat, 255);
  }
}

void renderAudioRainbow() {
  if (beat) animPos += 2048;                         // salto na batida
  fill_rainbow(leds, NUM_LEDS, (uint8_t)(animPos >> 8), 2);
  uint8_t b = level > 30 ? level : 30;
  nscale8(leds, NUM_LEDS, b);
}

void renderFrame(uint32_t dt) {
  animPos += dt * (8 + cfg.speed);
  switch (cfg.mode) {
    case MODE_SOLID:         renderSolid(); break;
    case MODE_RAINBOW:       renderRainbow(); break;
    case MODE_CHASE:         renderChase(); break;
    case MODE_WAVE:          renderWave(); break;
    case MODE_TWINKLE:       renderTwinkle(); break;
    case MODE_FIRE:          renderFire(); break;
    case MODE_VU:            renderVU(); break;
    case MODE_BEAT_PULSE:    renderBeatPulse(); break;
    case MODE_BEAT_COMETS:   renderBeatComets(); break;
    case MODE_AUDIO_RAINBOW: renderAudioRainbow(); break;
    default:                 cfg.mode = MODE_SOLID; break;
  }
}

// ============================================================================
// Persistência (flash, via Preferences)
// ============================================================================

void loadSettings() {
  prefs.begin("light", false);
  Settings s;
  if (prefs.getBytes("cfg", &s, sizeof(s)) == sizeof(s) &&
      s.magic == SETTINGS_MAGIC && s.mode < MODE_COUNT) cfg = s;
  staSsid = prefs.getString("ssid", DEFAULT_SSID);
  staPass = prefs.getString("pass", DEFAULT_PASS);
}

void markDirty() {
  dirty = true;
  lastChangeMs = millis();
}

void saveIfNeeded() {
  if (dirty && millis() - lastChangeMs > SAVE_DELAY_MS) {
    prefs.putBytes("cfg", &cfg, sizeof(cfg));
    dirty = false;
  }
}

// ============================================================================
// Comandos (página web e USB) — mesmos do guia
// ============================================================================

void setMode(uint8_t m) {
  cfg.mode = m % MODE_COUNT;
  fill_solid(leds, NUM_LEDS, CRGB::Black);
  memset(heat, 0, sizeof(heat));
  for (uint8_t c = 0; c < MAX_COMETS; c++) comets[c].alive = false;
}

String statusCsv() {
  return String(cfg.on) + ',' + cfg.mode + ',' + cfg.bri + ',' + cfg.hue + ',' +
         cfg.sat + ',' + cfg.speed + ',' + cfg.sens + ',' + cfg.autoCycle + ',' + MODE_COUNT;
}

void applyCommand(char cmd, long v) {
  uint8_t b = (uint8_t)constrain(v, 0, 255);
  switch (cmd) {
    case 'o': cfg.on = b ? 1 : 0; break;
    case 't': cfg.on = !cfg.on; break;
    case 'm': setMode(b); break;
    case 'n': setMode(cfg.mode + 1); break;
    case 'p': setMode(cfg.mode + MODE_COUNT - 1); break;
    case 'b': cfg.bri = b; break;
    case 'h': cfg.hue = b; break;
    case 'c': cfg.sat = b; break;
    case 's': cfg.speed = b; break;
    case 'g': cfg.sens = b; break;
    case 'a': cfg.autoCycle = b ? 1 : 0; break;
    default: return;
  }
  markDirty();
}

String usbLine;
void readUsb() {
  while (Serial.available()) {
    char ch = (char)Serial.read();
    if (ch == '\r') continue;
    if (ch != '\n') { if (usbLine.length() < 24) usbLine += ch; continue; }
    if (usbLine.length()) {
      if (usbLine[0] != '?') applyCommand(usbLine[0], usbLine.substring(1).toInt());
      Serial.println("S " + statusCsv());
    }
    usbLine = "";
  }
}

// ============================================================================
// Página
// ============================================================================

static const char INDEX_HTML[] PROGMEM = R"HTML(<!DOCTYPE html>
<html lang="pt-BR"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Light · Tubo</title>
<style>
:root{--bg:#0c0d10;--p:#16181d;--l:#2a2e36;--t:#e8e4da;--m:#8b8478;--a:#ffb020}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--t);font:15px system-ui,sans-serif;padding:16px}
main{max-width:520px;margin:auto}h1{font-size:1.2rem;margin:0 0 4px}.sub{color:var(--m);font-size:.85rem;margin:0 0 14px}
section{background:var(--p);border:1px solid var(--l);border-radius:12px;padding:14px;margin-bottom:12px}
h2{font-size:.72rem;text-transform:uppercase;letter-spacing:.08em;color:var(--m);margin:0 0 10px}
.grid{display:grid;grid-template-columns:repeat(2,1fr);gap:8px}
button{background:#0e1014;color:var(--t);border:1px solid var(--l);border-radius:10px;padding:12px 8px;font-size:.92rem;cursor:pointer}
button.on{border-color:var(--a);color:var(--a)}
#pwr{width:100%;font-weight:700;font-size:1rem;margin-bottom:10px}#pwr.on{background:var(--a);color:#1a1206}
.row{display:flex;align-items:center;gap:10px;margin:8px 0}.row label{width:96px;color:var(--m);font-size:.85rem}
.row input[type=range]{flex:1}.row span{width:34px;text-align:right;font-variant-numeric:tabular-nums;font-size:.85rem}
#hue{background:linear-gradient(90deg,red,#ff0,#0f0,#0ff,#00f,#f0f,red);border-radius:6px;height:8px;-webkit-appearance:none;appearance:none}
.meter{height:10px;background:#0e1014;border-radius:6px;overflow:hidden}.meter div{height:100%;width:0;background:var(--a);transition:width .1s}
input[type=text],input[type=password]{width:100%;padding:10px;border-radius:8px;border:1px solid var(--l);background:#0e1014;color:var(--t);margin-bottom:8px}
.tag{font-size:.75rem;color:var(--m)}details summary{cursor:pointer;color:var(--m)}
</style></head><body><main>
<h1>Light · Tubo</h1><p class="sub" id="st">conectando…</p>
<section><button id="pwr">Ligado</button>
<div class="row"><label>Brilho</label><input type="range" id="b" min="0" max="255"><span id="bv"></span></div>
<div class="row"><label>Cor</label><input type="range" id="hue" min="0" max="255"><span id="hv"></span></div>
<div class="row"><label>Saturação</label><input type="range" id="c" min="0" max="255"><span id="cv"></span></div>
<div class="row"><label>Velocidade</label><input type="range" id="s" min="0" max="255"><span id="sv"></span></div></section>
<section><h2>Padrões</h2><div class="grid" id="modes"></div>
<div class="row"><label>Auto</label><button id="auto" style="flex:1">Trocar sozinho na batida</button></div></section>
<section><h2>Microfone</h2><div class="meter" id="mt"><div id="lv"></div></div>
<div class="row"><label>Sensibilidade</label><input type="range" id="g" min="0" max="255"><span id="gv"></span></div></section>
<section><details><summary>Wi-Fi</summary><p class="tag" id="net"></p>
<form method="POST" action="/wifi"><input type="text" name="ssid" placeholder="Nome da rede">
<input type="password" name="pass" placeholder="Senha"><button type="submit">Salvar e reiniciar</button></form></details></section>
</main><script>
const NAMES=["Cor sólida","Arco-íris","Cometa","Ondas","Estrelas","Fogo","VU (áudio)","Pulso na batida","Cometas na batida","Arco-íris no som"];
const $=id=>document.getElementById(id);let st=null,busy={},last=0;
NAMES.forEach((n,i)=>{const b=document.createElement('button');b.textContent=n;b.onclick=()=>send({m:i});$('modes').appendChild(b)});
function send(o){fetch('/api/set?'+new URLSearchParams(o)).then(r=>r.json()).then(show).catch(()=>{})}
function show(j){if(!j.state)return;st=j.state;$('st').textContent=j.ap?'Ponto de acesso · '+j.ip:'Rede '+j.ssid+' · '+j.ip;
$('net').textContent=j.ap?'Sem Wi-Fi configurado: conectado direto no Light-Tubo.':'Conectado em '+j.ssid;
const p=$('pwr');p.classList.toggle('on',!!st.on);p.textContent=st.on?'Ligado':'Desligado';
[...$('modes').children].forEach((b,i)=>b.classList.toggle('on',i==st.mode));$('auto').classList.toggle('on',!!st.auto);
[['b','bri'],['hue','hue'],['c','sat'],['s','speed'],['g','sens']].forEach(([id,k])=>{if(!busy[id])$(id).value=st[k];$((id=='hue'?'h':id)+'v').textContent=st[k]})}
function poll(){fetch('/api/state').then(r=>r.json()).then(j=>{show(j);$('lv').style.width=(j.level/2.55)+'%'}).catch(()=>{$('st').textContent='sem conexão'})}
$('pwr').onclick=()=>send({o:st&&st.on?0:1});$('auto').onclick=()=>send({a:st&&st.auto?0:1});
[['b','b'],['hue','h'],['c','c'],['s','s'],['g','g']].forEach(([id,k])=>{const el=$(id);let t=0;
el.addEventListener('pointerdown',()=>busy[id]=1);el.addEventListener('pointerup',()=>setTimeout(()=>busy[id]=0,600));
el.addEventListener('input',()=>{clearTimeout(t);t=setTimeout(()=>send({[k]:el.value}),60)})});
poll();setInterval(poll,500);
</script></body></html>)HTML";

String stateJson() {
  String ip = apMode ? WiFi.softAPIP().toString() : WiFi.localIP().toString();
  String ssid = apMode ? String(AP_SSID) : staSsid;
  ssid.replace("\\", "\\\\");
  ssid.replace("\"", "\\\"");
  String j = "{";
  j += "\"ap\":"; j += apMode ? "true" : "false";
  j += ",\"ip\":\"" + ip + "\"";
  j += ",\"ssid\":\"" + ssid + "\"";
  j += ",\"level\":" + String(level);
  j += ",\"state\":{";
  j += "\"on\":" + String(cfg.on);
  j += ",\"mode\":" + String(cfg.mode);
  j += ",\"bri\":" + String(cfg.bri);
  j += ",\"hue\":" + String(cfg.hue);
  j += ",\"sat\":" + String(cfg.sat);
  j += ",\"speed\":" + String(cfg.speed);
  j += ",\"sens\":" + String(cfg.sens);
  j += ",\"auto\":" + String(cfg.autoCycle);
  j += ",\"modes\":" + String(MODE_COUNT);
  j += "}}";
  return j;
}

void handleRoot() { server.send_P(200, "text/html; charset=utf-8", INDEX_HTML); }
void handleState() { server.send(200, "application/json", stateJson()); }

void handleSet() {
  const char* keys = "ombhcsgant";
  for (const char* k = keys; *k; k++) {
    String name(*k);
    if (server.hasArg(name)) applyCommand(*k, server.arg(name).toInt());
  }
  server.send(200, "application/json", stateJson());
}

void handleWifi() {
  String ssid = server.arg("ssid");
  String pass = server.arg("pass");
  if (ssid.length() == 0 || ssid.length() > 32 || pass.length() > 64) {
    server.send(400, "text/plain; charset=utf-8", "Rede ou senha inválida");
    return;
  }
  prefs.putString("ssid", ssid);
  prefs.putString("pass", pass);
  ssid.replace("<", "&lt;");
  server.send(200, "text/html; charset=utf-8",
              "<meta name=viewport content='width=device-width'>"
              "<p style='font-family:sans-serif'>Salvo. Reiniciando… "
              "Conecte o celular na rede <b>" + ssid + "</b> e abra "
              "<b>http://light.local</b> (ou o IP no roteador).</p>");
  delay(500);
  ESP.restart();
}

void startWifi() {
  bool ok = false;
  if (staSsid.length()) {
    WiFi.mode(WIFI_STA);
    WiFi.setHostname(HOSTNAME);
    WiFi.begin(staSsid.c_str(), staPass.c_str());
    uint32_t start = millis();
    while (WiFi.status() != WL_CONNECTED && millis() - start < STA_TIMEOUT_MS) {
      delay(100);
    }
    ok = WiFi.status() == WL_CONNECTED;
  }
  if (!ok) {
    apMode = true;
    WiFi.mode(WIFI_AP);
    WiFi.softAP(AP_SSID, AP_PASS);
  }
  WiFi.setSleep(false);                  // resposta mais rápida da página

  MDNS.begin(HOSTNAME);
  MDNS.addService("http", "tcp", 80);

  server.on("/", handleRoot);
  server.on("/api/state", handleState);
  server.on("/api/set", handleSet);
  server.on("/wifi", HTTP_POST, handleWifi);
  server.onNotFound(handleRoot);
  server.begin();

  Serial.print("#IP ");
  Serial.println(apMode ? WiFi.softAPIP() : WiFi.localIP());
}

// ============================================================================
// Botão
// ============================================================================

bool     btnLast = HIGH;
bool     btnStable = HIGH;
uint32_t btnChangeMs = 0;
uint32_t btnDownMs = 0;
bool     btnLongDone = false;

void readButton() {
  bool r = digitalRead(BUTTON_PIN);
  uint32_t now = millis();
  if (r != btnLast) { btnLast = r; btnChangeMs = now; }
  if (now - btnChangeMs < 25) return;   // debounce

  if (r != btnStable) {
    btnStable = r;
    if (r == LOW) {                     // apertou
      btnDownMs = now;
      btnLongDone = false;
    } else if (!btnLongDone) {          // soltou rápido = próximo padrão
      if (!cfg.on) cfg.on = 1;
      else setMode(cfg.mode + 1);
      markDirty();
    }
  }
  if (btnStable == LOW && !btnLongDone && now - btnDownMs > LONG_PRESS_MS) {
    btnLongDone = true;                 // segurou = liga/desliga
    cfg.on = !cfg.on;
    markDirty();
  }
}

// ============================================================================
// Auto (troca de padrão sozinho)
// ============================================================================

uint32_t autoLastMs = 0;
uint16_t autoLastBeat = 0;
void autoCycleStep() {
  if (!cfg.autoCycle || !cfg.on) { autoLastMs = millis(); autoLastBeat = beatCount; return; }
  if (beatCount - autoLastBeat >= 32 || millis() - autoLastMs > 45000UL) {
    uint8_t m = cfg.mode;
    while (m == cfg.mode || m == MODE_SOLID) m = random8(MODE_COUNT);
    setMode(m);
    autoLastMs = millis();
    autoLastBeat = beatCount;
    // não grava a configuração a cada troca automática
  }
}

// ============================================================================

void setup() {
  pinMode(BUTTON_PIN, INPUT_PULLUP);
  Serial.begin(115200);
  analogReadResolution(12);
  analogSetPinAttenuation(MIC_PIN, ADC_11db);   // faixa 0–3,3 V

  loadSettings();
  random16_add_entropy(analogRead(MIC_PIN));

  FastLED.addLeds<LED_TYPE, LED_PIN, COLOR_ORDER>(leds, NUM_LEDS);
  FastLED.setMaxPowerInVoltsAndMilliamps(5, MAX_MILLIAMPS);
  FastLED.setCorrection(TypicalLEDStrip);
  FastLED.clear(true);
  neopixelWrite(ONBOARD_LED, 0, 0, 0);          // apaga o LED RGB da placa

  startWifi();
  lastFrameMs = millis();
}

void loop() {
  uint32_t now = millis();

  server.handleClient();
  readUsb();
  readButton();
  sampleMic();
  autoCycleStep();

  if (now - lastFrameMs >= FRAME_MS) {
    uint32_t dt = now - lastFrameMs;
    lastFrameMs = now;
    renderFrame(dt);
    FastLED.setBrightness(cfg.on ? cfg.bri : 0);
    FastLED.show();
  }

  saveIfNeeded();
}
