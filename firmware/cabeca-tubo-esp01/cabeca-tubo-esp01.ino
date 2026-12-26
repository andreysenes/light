/*
 * Light — Cabeça do tubo (ESP-01 / ESP8266)
 *
 * Serve a página web de controle e repassa os comandos ao Pro Micro pela UART.
 *
 *  - Conecta no Wi-Fi salvo. Sem rede (ou rede fora do ar): cria o ponto de
 *    acesso "Light-Tubo" (senha "luz12345") em http://192.168.4.1
 *  - Na rede de casa: http://light.local (mDNS) ou o IP que o roteador deu.
 *  - Rede e senha podem ser trocadas pela própria página (seção Wi-Fi).
 *
 * Protocolo com o Pro Micro: docs/24-CABECA-TUBO.md
 *  - ESP_ONE_WAY 1 (padrão): só o fio TX do ESP → RX do Pro Micro. Cada
 *    comando vai com moldura e checksum e é repetido; a página mostra o
 *    estado que o próprio ESP guarda (botão da cabeça não aparece nela).
 *  - ESP_ONE_WAY 0: dois fios. O Pro Micro manda '>' quando pode receber,
 *    "S ..." (estado) e "L<n>" (nível do microfone).
 *
 * Placa: "Generic ESP8266 Module", Flash 1MB (FS: none), upload a 115200.
 * IMPORTANTE: nada de Serial.print de debug — a Serial é o fio do Pro Micro.
 */

#include <ESP8266WiFi.h>
#include <ESP8266WebServer.h>
#include <ESP8266mDNS.h>
#include <EEPROM.h>

// Wi-Fi padrão (opcional). Pode deixar vazio e configurar pela página.
const char* DEFAULT_SSID = "";
const char* DEFAULT_PASS = "";

const char* AP_SSID   = "Light-Tubo";
const char* AP_PASS   = "luz12345";     // mínimo 8 caracteres
const char* HOSTNAME  = "light";
const uint32_t STA_TIMEOUT_MS = 15000;

// Igual ao ESP_ONE_WAY do firmware do Pro Micro.
#define ESP_ONE_WAY 1
#define ONE_WAY_REPEATS  6     // cada comando é enviado 6 vezes...
#define ONE_WAY_GAP_MS   7     // ...com 7 ms entre envios (fora de fase com os 20 ms do Pro Micro)
#define MODE_COUNT       10

ESP8266WebServer server(80);

// ---------------------------------------------------------------------------
// Credenciais na EEPROM emulada
// ---------------------------------------------------------------------------
struct WifiCreds {
  uint8_t magic;
  char ssid[33];
  char pass[65];
};
#define CREDS_MAGIC 0x5C
WifiCreds creds;

// Estado que o ESP guarda (modo de um fio: ele não recebe o estado do Pro Micro)
struct LocalState {
  uint8_t magic, on, mode, bri, hue, sat, speed, sens, autoCycle;
};
#define STATE_MAGIC 0x3D
#define STATE_ADDR  sizeof(WifiCreds)
LocalState st = { STATE_MAGIC, 1, 3, 160, 160, 255, 100, 128, 0 };  // = padrão do Pro Micro
bool stDirty = false;
uint32_t stChangedMs = 0;

void loadCreds() {
  EEPROM.begin(sizeof(WifiCreds) + sizeof(LocalState));
  LocalState s;
  EEPROM.get(STATE_ADDR, s);
  if (s.magic == STATE_MAGIC && s.mode < MODE_COUNT) st = s;
  EEPROM.get(0, creds);
  if (creds.magic != CREDS_MAGIC) {
    memset(&creds, 0, sizeof(creds));
    strncpy(creds.ssid, DEFAULT_SSID, sizeof(creds.ssid) - 1);
    strncpy(creds.pass, DEFAULT_PASS, sizeof(creds.pass) - 1);
  }
  creds.ssid[sizeof(creds.ssid) - 1] = '\0';
  creds.pass[sizeof(creds.pass) - 1] = '\0';
}

void saveCreds() {
  creds.magic = CREDS_MAGIC;
  EEPROM.put(0, creds);
  EEPROM.commit();
}

// ---------------------------------------------------------------------------
// Ponte serial com o Pro Micro
// ---------------------------------------------------------------------------
String pending;              // comandos esperando o próximo '>'
String rxLine;
String lastStatus = "";      // "1,3,160,160,255,100,128,0,10"
uint8_t micLevel = 0;
bool apMode = false;

String stateCsv() {
  return String(st.on) + ',' + st.mode + ',' + st.bri + ',' + st.hue + ',' +
         st.sat + ',' + st.speed + ',' + st.sens + ',' + st.autoCycle + ',' + MODE_COUNT;
}

void applyLocal(char c, long v) {
  uint8_t b = (uint8_t)constrain(v, 0, 255);
  switch (c) {
    case 'o': st.on = b ? 1 : 0; break;
    case 't': st.on = !st.on; break;
    case 'm': st.mode = b % MODE_COUNT; break;
    case 'n': st.mode = (st.mode + 1) % MODE_COUNT; break;
    case 'p': st.mode = (st.mode + MODE_COUNT - 1) % MODE_COUNT; break;
    case 'b': st.bri = b; break;
    case 'h': st.hue = b; break;
    case 'c': st.sat = b; break;
    case 's': st.speed = b; break;
    case 'g': st.sens = b; break;
    case 'a': st.autoCycle = b ? 1 : 0; break;
  }
  stDirty = true;
  stChangedMs = millis();
}

#if ESP_ONE_WAY
// Fila de envio com repetição
struct OutMsg { char cmd; String line; uint8_t left; };
#define OUT_SLOTS 8
OutMsg outq[OUT_SLOTS];
uint8_t outNext = 0;
uint8_t seq = 0;
uint32_t lastSendMs = 0;

void pushOut(char cmd, const String& line, uint8_t repeats, bool replaceSame) {
  int slot = -1;
  for (int i = 0; i < OUT_SLOTS; i++) {
    if (replaceSame && outq[i].left && outq[i].cmd == cmd) { slot = i; break; }
  }
  if (slot < 0) for (int i = 0; i < OUT_SLOTS; i++) if (!outq[i].left) { slot = i; break; }
  if (slot < 0) slot = outNext;                       // fila cheia: sobrescreve
  outq[slot].cmd = cmd;
  outq[slot].line = line;
  outq[slot].left = repeats;
}

void queueFramed(char c, long v) {
  seq = (seq + 1) % 100;
  String body = String(seq < 10 ? "0" : "") + String(seq) + c + String(v);
  uint8_t x = 0;
  for (unsigned i = 0; i < body.length(); i++) x ^= (uint8_t)body[i];
  char hx[3];
  snprintf(hx, sizeof(hx), "%02X", x);
  // 'n', 'p' e 't' não substituem: cada clique conta
  bool replace = !(c == 'n' || c == 'p' || c == 't');
  pushOut(c, "@" + body + "*" + hx, ONE_WAY_REPEATS, replace);
}

void serviceOut() {
  if (millis() - lastSendMs < ONE_WAY_GAP_MS) return;
  for (int k = 0; k < OUT_SLOTS; k++) {
    uint8_t i = (outNext + k) % OUT_SLOTS;
    if (outq[i].left) {
      Serial.print(outq[i].line);
      Serial.print('\n');
      outq[i].left--;
      outNext = (i + 1) % OUT_SLOTS;
      lastSendMs = millis();
      return;
    }
  }
}
#endif

void queueCmd(char c, long v) {
  applyLocal(c, v);
#if ESP_ONE_WAY
  queueFramed(c, v);
  lastStatus = stateCsv();
  return;
#endif
  // Substitui um comando igual ainda não enviado (ex.: slider arrastado)
  String key = String('\n') + c;
  String all = String('\n') + pending;
  int at = all.indexOf(key);
  if (at >= 0) {
    int end = all.indexOf('\n', at + 1);
    all.remove(at, end - at);
    pending = all.substring(1);
  }
  if (pending.length() > 48) return; // Pro Micro lê ~4 ms por janela
  pending += c;
  pending += String(v);
  pending += '\n';
}

void queueRaw(const String& line) {
#if ESP_ONE_WAY
  if (line == "?") return;                 // sem fio de volta: não há resposta
  pushOut('#', line, 3, false);
  return;
#endif
  if (pending.length() + line.length() < 60) {
    pending += line;
    pending += '\n';
  }
}

void handleSerialLine(const String& line) {
  if (line.startsWith("S ")) {
    lastStatus = line.substring(2);
    lastStatus.trim();
  } else if (line.length() > 1 && line[0] == 'L') {
    micLevel = (uint8_t)constrain(line.substring(1).toInt(), 0, 255);
  }
}

void serviceSerial() {
  while (Serial.available()) {
    char ch = (char)Serial.read();
    if (ch == '>') {
      if (pending.length()) {
        Serial.print(pending);
        pending = "";
      }
    } else if (ch == '\n') {
      handleSerialLine(rxLine);
      rxLine = "";
    } else if (ch != '\r') {
      if (rxLine.length() < 64) rxLine += ch;
      else rxLine = "";
    }
  }
}

// ---------------------------------------------------------------------------
// Página
// ---------------------------------------------------------------------------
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
<section><h2>Microfone</h2><div class="meter" id="mt"><div id="lv"></div></div><p class="tag" id="ow" hidden>Nível do microfone e mudanças feitas pelo botão não aparecem aqui (ESP ligado só por um fio).</p>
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
function poll(){fetch('/api/state').then(r=>r.json()).then(j=>{show(j);$('lv').style.width=(j.level/2.55)+'%';$('mt').hidden=!!j.oneway;$('ow').hidden=!j.oneway}).catch(()=>{$('st').textContent='sem conexão'})}
$('pwr').onclick=()=>send({o:st&&st.on?0:1});$('auto').onclick=()=>send({a:st&&st.auto?0:1});
[['b','b'],['hue','h'],['c','c'],['s','s'],['g','g']].forEach(([id,k])=>{const el=$(id);let t=0;
el.addEventListener('pointerdown',()=>busy[id]=1);el.addEventListener('pointerup',()=>setTimeout(()=>busy[id]=0,600));
el.addEventListener('input',()=>{clearTimeout(t);t=setTimeout(()=>send({[k]:el.value}),60)})});
poll();setInterval(poll,500);
</script></body></html>)HTML";

// ---------------------------------------------------------------------------
// API
// ---------------------------------------------------------------------------
String stateJson() {
  // lastStatus: on,mode,bri,hue,sat,speed,sens,auto,modeCount
  long f[9] = {0};
  int idx = 0, start = 0;
  for (int i = 0; i <= (int)lastStatus.length() && idx < 9; i++) {
    if (i == (int)lastStatus.length() || lastStatus[i] == ',') {
      f[idx++] = lastStatus.substring(start, i).toInt();
      start = i + 1;
    }
  }
  String ip = apMode ? WiFi.softAPIP().toString() : WiFi.localIP().toString();
  String j = "{";
  j += "\"ap\":"; j += apMode ? "true" : "false";
  j += ",\"ip\":\"" + ip + "\"";
  String ssid = apMode ? String(AP_SSID) : String(creds.ssid);
  ssid.replace("\\", "\\\\");
  ssid.replace("\"", "\\\"");
  j += ",\"ssid\":\"" + ssid + "\"";
  j += ",\"level\":" + String(micLevel);
  j += ",\"oneway\":"; j += ESP_ONE_WAY ? "true" : "false";
  if (idx >= 8) {
    j += ",\"state\":{";
    j += "\"on\":" + String(f[0]);
    j += ",\"mode\":" + String(f[1]);
    j += ",\"bri\":" + String(f[2]);
    j += ",\"hue\":" + String(f[3]);
    j += ",\"sat\":" + String(f[4]);
    j += ",\"speed\":" + String(f[5]);
    j += ",\"sens\":" + String(f[6]);
    j += ",\"auto\":" + String(f[7]);
    j += ",\"modes\":" + String(f[8]);
    j += "}";
  }
  j += "}";
  return j;
}

void handleRoot() {
  server.send_P(200, "text/html; charset=utf-8", INDEX_HTML);
}

void handleState() {
  server.send(200, "application/json", stateJson());
}

void handleSet() {
  // parâmetros de uma letra = comandos do protocolo (o,m,b,h,c,s,g,a,n,p,t)
  const char* keys = "ombhcsgant";
  for (const char* k = keys; *k; k++) {
    String name(*k);
    if (server.hasArg(name)) queueCmd(*k, server.arg(name).toInt());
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
  memset(&creds, 0, sizeof(creds));
  ssid.toCharArray(creds.ssid, sizeof(creds.ssid));
  pass.toCharArray(creds.pass, sizeof(creds.pass));
  saveCreds();
  ssid.replace("<", "&lt;");
  server.send(200, "text/html; charset=utf-8",
              "<meta name=viewport content='width=device-width'>"
              "<p style='font-family:sans-serif'>Salvo. Reiniciando… "
              "Conecte o celular na rede <b>" + ssid + "</b> e abra "
              "<b>http://light.local</b> (ou o IP no roteador).</p>");
  delay(500);
  ESP.restart();
}

// ---------------------------------------------------------------------------

bool connectSta() {
  if (strlen(creds.ssid) == 0) return false;
  WiFi.mode(WIFI_STA);
  WiFi.hostname(HOSTNAME);
  WiFi.begin(creds.ssid, creds.pass);
  uint32_t start = millis();
  while (WiFi.status() != WL_CONNECTED && millis() - start < STA_TIMEOUT_MS) {
    delay(100);
    serviceSerial();
  }
  return WiFi.status() == WL_CONNECTED;
}

void startAp() {
  apMode = true;
  WiFi.mode(WIFI_AP);
  WiFi.softAP(AP_SSID, AP_PASS);
}

void setup() {
  Serial.begin(115200);
  loadCreds();

  if (!connectSta()) startAp();
  WiFi.setSleepMode(WIFI_NONE_SLEEP);   // resposta mais rápida da página

  MDNS.begin(HOSTNAME);
  MDNS.addService("http", "tcp", 80);

  server.on("/", handleRoot);
  server.on("/api/state", handleState);
  server.on("/api/set", handleSet);
  server.on("/wifi", HTTP_POST, handleWifi);
  server.onNotFound(handleRoot);         // portal: qualquer URL abre a página
  server.begin();

  String ip = apMode ? WiFi.softAPIP().toString() : WiFi.localIP().toString();
  queueRaw("#IP " + ip);                 // aparece no Serial Monitor do Pro Micro
  queueRaw("?");                         // pede o estado atual (só com dois fios)
#if ESP_ONE_WAY
  seq = ESP.random() % 100;                  // não repetir o último seq visto pelo Pro Micro
  lastStatus = stateCsv();
#endif
}

uint32_t lastAskMs = 0;

void loop() {
  serviceSerial();
  server.handleClient();
  MDNS.update();

#if ESP_ONE_WAY
  serviceOut();
#endif

  // Guarda o estado local na flash 3 s depois da última mudança
  if (stDirty && millis() - stChangedMs > 3000) {
    stDirty = false;
    EEPROM.put(STATE_ADDR, st);
    EEPROM.commit();
  }

  // Ainda sem estado (Pro Micro ligou depois)? Pergunta de novo.
  if (!ESP_ONE_WAY && lastStatus.length() == 0 && millis() - lastAskMs > 2000) {
    lastAskMs = millis();
    queueRaw("?");
  }
}
