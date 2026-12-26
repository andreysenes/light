/*
 * Light — Cabeça do tubo (Pro Micro)
 *
 * Pro Micro 5V (ATmega32U4) controla sozinho o tubo WS2812B (4 m, 200 LEDs)
 * pela saída XLR (1=GND, 2=+5V, 3=DATA).
 *
 *  - ESP-01 na Serial1 (página web)       → docs/24-CABECA-TUBO.md
 *    Por padrão só o fio TX do ESP → RX (D0) do Pro Micro (ESP_ONE_WAY 1).
 *  - Microfone analógico (MAX4466) no A0  → nível + detecção de batida
 *  - Botão tátil no pino 7                → clique = próximo padrão
 *                                           segurar = liga / desliga
 *  - USB Serial aceita os mesmos comandos (teste sem ESP-01)
 *
 * Biblioteca: FastLED (Gerenciador de Bibliotecas da Arduino IDE)
 * Placa: "Arduino Leonardo" ou "SparkFun Pro Micro 5V/16MHz"
 */

#include <FastLED.h>
#include <EEPROM.h>

// ============================================================================
// Configuração
// ============================================================================

#define LED_PIN       5          // DATA → XLR pino 3
#define NUM_LEDS      200        // 4 m × 50 LED/m
#define LED_TYPE      WS2812B    // tubo D15 antigo: WS2811
#define COLOR_ORDER   GRB        // se vermelho/verde trocados: RGB

#define MIC_PIN       A0         // saída OUT do MAX4466
#define BUTTON_PIN    7          // botão → GND (pull-up interno)
#define ESP_BAUD      115200

// De onde vem a corrente do tubo:
//   0 = só o USB do Pro Micro (≤ 500 mA no total: tubo fica fraco, só teste)
//   1 = fonte SMPS 5 V 10 A 50 W dentro da cabeça (padrão)
#define POWER_FROM_SUPPLY 1

// 1 = há um par de fios grossos levando 5 V/GND da fonte direto à ponta
//     final do tubo (injeção). Libera mais corrente sem passar tudo no XLR.
#define TUBE_END_INJECTION 0

#if POWER_FROM_SUPPLY && TUBE_END_INJECTION
  #define MAX_MILLIAMPS 8000     // fonte 10 A com folga de 20 %
#elif POWER_FROM_SUPPLY
  #define MAX_MILLIAMPS 4000     // limite do contato/cabo XLR barato
#else
  #define MAX_MILLIAMPS 350      // sobra p/ Pro Micro + ESP-01 no USB
#endif

// 1 = só o fio TX do ESP → RX do Pro Micro (sem fio no RX do ESP, sem divisor).
//     O ESP repete cada comando várias vezes e o Pro Micro usa 50 fps para
//     deixar mais tempo livre entre os show() (ver docs/24-CABECA-TUBO.md).
// 0 = dois fios (com divisor no RX do ESP): controle de fluxo com '>' e a
//     página mostra o estado real e o nível do microfone.
// Tem que ser igual ao ESP_ONE_WAY do firmware do ESP-01.
#define ESP_ONE_WAY     1

#if ESP_ONE_WAY
  #define FRAME_MS      20       // 50 fps: ~14 ms livres por quadro p/ a UART
#else
  #define FRAME_MS      10       // ~100 fps alvo
#endif
#define ESP_POLL_MS     40       // frequência com que o ESP pode falar
#define ESP_WINDOW_US   4000     // janela de recepção após cada '>'
#define SAVE_DELAY_MS   3000     // grava EEPROM 3 s após a última mudança
#define LONG_PRESS_MS   800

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

#define SETTINGS_MAGIC 0xA7
#define SETTINGS_ADDR  0

Settings cfg = { SETTINGS_MAGIC, 1, MODE_WAVE, 160, 160, 255, 100, 128, 0 };

CRGB leds[NUM_LEDS];
uint8_t heat[NUM_LEDS];

bool     dirty = false;
uint32_t lastChangeMs = 0;
uint32_t lastFrameMs = 0;
uint32_t lastPollMs = 0;
uint32_t lastStatusMs = 0;
uint32_t lastLevelMs = 0;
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
  int mn = 1023, mx = 0;
  for (uint8_t i = 0; i < 32; i++) {   // ~3,5 ms de janela
    int v = analogRead(MIC_PIN);
    if (v < mn) mn = v;
    if (v > mx) mx = v;
  }
  float p2p = (float)(mx - mn);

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
// Persistência
// ============================================================================

void loadSettings() {
  Settings s;
  EEPROM.get(SETTINGS_ADDR, s);
  if (s.magic == SETTINGS_MAGIC && s.mode < MODE_COUNT) cfg = s;
}

void markDirty() {
  dirty = true;
  lastChangeMs = millis();
}

void saveIfNeeded() {
  if (dirty && millis() - lastChangeMs > SAVE_DELAY_MS) {
    EEPROM.put(SETTINGS_ADDR, cfg);   // put usa update: só grava bytes que mudaram
    dirty = false;
  }
}

// ============================================================================
// Protocolo (ESP-01 e USB) — uma linha por comando, ver docs/24-CABECA-TUBO.md
// ============================================================================

void sendStatus(Print &out) {
  out.print(F("S "));
  out.print(cfg.on);        out.print(',');
  out.print(cfg.mode);      out.print(',');
  out.print(cfg.bri);       out.print(',');
  out.print(cfg.hue);       out.print(',');
  out.print(cfg.sat);       out.print(',');
  out.print(cfg.speed);     out.print(',');
  out.print(cfg.sens);      out.print(',');
  out.print(cfg.autoCycle); out.print(',');
  out.println(MODE_COUNT);
}

void broadcastStatus() {
#if !ESP_ONE_WAY
  sendStatus(Serial1);
#endif
  if (Serial) sendStatus(Serial);
  lastStatusMs = millis();
}

void setMode(uint8_t m) {
  cfg.mode = m % MODE_COUNT;
  fill_solid(leds, NUM_LEDS, CRGB::Black);
  memset(heat, 0, sizeof(heat));
  for (uint8_t c = 0; c < MAX_COMETS; c++) comets[c].alive = false;
}

// Linha com moldura do ESP no modo de um fio só: "@<seq 2 dígitos><comando>*<hh>"
// hh = XOR (hex) dos caracteres entre '@' e '*'. Repetições com o mesmo seq
// são ignoradas, para 'n' (próximo) não pular vários padrões.
int8_t lastFramedSeq = -1;
void handleCommand(char *line);
void handleFramed(char *line) {
  char *star = strchr(line, '*');
  if (!star || star - line < 4) return;
  uint8_t x = 0;
  for (char *c = line + 1; c < star; c++) x ^= (uint8_t)*c;
  if ((uint8_t)strtol(star + 1, NULL, 16) != x) return;    // linha corrompida
  if (!isdigit(line[1]) || !isdigit(line[2])) return;
  int8_t seq = (line[1] - '0') * 10 + (line[2] - '0');
  if (seq == lastFramedSeq) return;                         // repetição
  lastFramedSeq = seq;
  *star = '\0';
  handleCommand(line + 3);
}

void handleCommand(char *line) {
  char cmd = line[0];
  if (cmd == '@') { handleFramed(line); return; }
  if (cmd == '\0') return;
  if (cmd == '#') {                   // mensagem informativa do ESP (ex.: IP)
    if (Serial) Serial.println(line);
    return;
  }
  long v = atol(line + 1);
  uint8_t b = (uint8_t)constrain(v, 0, 255);
  bool changed = true;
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
    case '?': changed = false; break;
    default: return;                   // lixo (ex.: boot do ESP a 74880 baud)
  }
  if (changed) markDirty();
  broadcastStatus();
}

struct LineReader {
  char buf[32];
  uint8_t len = 0;
  void feed(char ch) {
    if (ch == '\r') return;
    if (ch == '@') len = 0;            // início de moldura: descarta lixo anterior
    if (ch == '\n') {
      buf[len] = '\0';
      handleCommand(buf);
      len = 0;
      return;
    }
    if (len < sizeof(buf) - 1) buf[len++] = ch;
    else len = 0;                      // linha longa demais: descarta
  }
};

LineReader espReader;
LineReader usbReader;

void readUsb() {
  while (Serial.available()) usbReader.feed((char)Serial.read());
}

void readEsp() {
  while (Serial1.available()) espReader.feed((char)Serial1.read());
}

// FastLED.show() desliga interrupções (~6 ms para 200 LEDs) e a UART do 32U4
// só guarda 2 bytes. Por isso o ESP só transmite depois de receber '>' e
// nós escutamos uma janela curta logo após o show().
void pollEsp() {
  Serial1.write('>');
  uint32_t start = micros();
  uint32_t lastByte = start;
  bool got = false;
  while (micros() - start < ESP_WINDOW_US) {
    if (Serial1.available()) {
      espReader.feed((char)Serial1.read());
      lastByte = micros();
      got = true;
    } else if (got && micros() - lastByte > 400) {
      break;                           // ESP terminou de falar
    }
  }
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
      broadcastStatus();
    }
  }
  if (btnStable == LOW && !btnLongDone && now - btnDownMs > LONG_PRESS_MS) {
    btnLongDone = true;                 // segurou = liga/desliga
    cfg.on = !cfg.on;
    markDirty();
    broadcastStatus();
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
    broadcastStatus();                 // não grava EEPROM a cada troca automática
  }
}

// ============================================================================

void setup() {
  pinMode(BUTTON_PIN, INPUT_PULLUP);
  Serial.begin(115200);                 // USB: debug e comandos
  Serial1.begin(ESP_BAUD);              // ESP-01

  loadSettings();
  random16_add_entropy(analogRead(MIC_PIN));

  FastLED.addLeds<LED_TYPE, LED_PIN, COLOR_ORDER>(leds, NUM_LEDS);
  FastLED.setMaxPowerInVoltsAndMilliamps(5, MAX_MILLIAMPS);
  FastLED.setCorrection(TypicalLEDStrip);
  FastLED.clear(true);

  lastFrameMs = millis();
}

void loop() {
  uint32_t now = millis();

  readUsb();
  readEsp();
  readButton();
  sampleMic();
  autoCycleStep();

  if (now - lastFrameMs >= FRAME_MS) {
    uint32_t dt = now - lastFrameMs;
    lastFrameMs = now;

    renderFrame(dt);
    FastLED.setBrightness(cfg.on ? cfg.bri : 0);
    FastLED.show();

#if !ESP_ONE_WAY
    if (now - lastPollMs >= ESP_POLL_MS) {
      lastPollMs = now;
      pollEsp();
    }
#endif
  }

#if !ESP_ONE_WAY
  if (now - lastLevelMs >= 100) {       // nível do microfone p/ a página
    lastLevelMs = now;
    Serial1.print('L');
    Serial1.println(level);
  }
#endif
  if (now - lastStatusMs >= 2000) broadcastStatus();

  saveIfNeeded();
}
