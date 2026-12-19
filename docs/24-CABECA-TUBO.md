# Cabeça do tubo — Pro Micro + ESP-01 + microfone + botão

Cabeça simples que **sozinha** controla o tubo WS2812B de **4 m (200 LEDs)**: recebe comandos da **página web** (ESP-01), ouve o ambiente pelo **microfone** (batida e volume) e troca de padrão pelo **botão**. A saída para o tubo é um **XLR 3 pinos**.

| Peça | Função |
|------|--------|
| **Pro Micro 5 V** (ATmega32U4) | Cérebro: gera os padrões, lê microfone e botão, manda DATA ao tubo |
| **ESP-01** (ESP8266) | Wi-Fi + página web de controle → comandos pela UART |
| **MAX4466** (microfone com amplificador) | Nível de som e detecção de batida |
| **TS-F007** (botão tátil) | Clique = próximo padrão · segurar = liga/desliga |
| **XLR 3 pinos fêmea** (painel) | 1 = GND · 2 = +5 V · 3 = DATA |
| **Tubo WS2812B** 5 V, 50 LED/m, 4 m | 200 pixels |
| **AMS1117-3.3** (módulo) | 3,3 V para ESP-01 e microfone |

> **Microfone:** o pedido citava "MAX3366"; esse chip não existe como microfone. O firmware assume o **MAX4466** (saída analógica). Um **MAX9814** também serve, ligado do mesmo jeito.
>
> **Tipo de LED:** docs antigas citam o tubo D15 como **WS2811**. Se for esse, troque `LED_TYPE` para `WS2811` e teste `COLOR_ORDER`.

Firmware:
- [firmware/cabeca-tubo-promicro/](../firmware/cabeca-tubo-promicro/)
- [firmware/cabeca-tubo-esp01/](../firmware/cabeca-tubo-esp01/)

---

## Diagrama

```
                         ┌──────────────────────── CABEÇA ─────────────────────────┐
 Fonte 5 V ──(borne)──┬──┼──► VCC Pro Micro                                         │
 (ou USB do Pro Micro)│  │                                                         │
                      ├──┼──► AMS1117-3.3 ──┬──► VCC + EN (CH_PD) ESP-01            │
                      │  │                  └──► VCC MAX4466                        │
                      ├──┼──► [1000 µF] ── GND                                      │
                      └──┼──────────────────────────────────────► XLR pino 2 (+5 V) │
                         │                                                         │
                         │  Pro Micro                                              │
                         │   D5 ──[470 Ω]───────────────────────► XLR pino 3 (DATA)│
                         │   TX (D1) ──[1 kΩ]──┬──► RX ESP-01                      │
                         │                     └─[2 kΩ]── GND   (divisor 5→3,3 V)  │
                         │   RX (D0) ◄────────────── TX ESP-01                     │
                         │   A0 ◄─────────────────── OUT MAX4466                   │
                         │   D7 ──── botão ──── GND                                │
                         │                                                         │
 GND ────────────────────┼── GND comum de tudo ──────────────────► XLR pino 1 + shell│
                         └─────────────────────────────────────────────────────────┘
                                                        │ cabo XLR
                                                        ▼
                                              Tubo WS2812B 4 m (DIN)
```

## Pinagem

| Pro Micro | Liga em | Observação |
|-----------|---------|------------|
| **VCC** | +5 V | Com fonte externa: entrar aqui, **não** no RAW |
| **GND** | GND comum | Fonte, ESP, mic, XLR pino 1 |
| **D5** | XLR pino 3 via **470 Ω** | DATA do tubo |
| **D1 / TX** | ESP-01 **RX** via divisor **1 kΩ / 2 kΩ** | ESP-01 não aceita 5 V no RX |
| **D0 / RX** | ESP-01 **TX** | Direto (3,3 V é lido como nível alto) |
| **A0** | MAX4466 **OUT** | |
| **D7** | Botão (outro lado no GND) | Pull-up interno; sem resistor |

### ESP-01

| Pino ESP-01 | Liga em |
|-------------|---------|
| **VCC** | 3,3 V (AMS1117) — **nunca 5 V** |
| **EN / CH_PD** | 3,3 V |
| **RST** | 3,3 V via 10 kΩ |
| **GPIO0** | 3,3 V via 10 kΩ (GND só para gravar) |
| **GPIO2** | 3,3 V via 10 kΩ |
| **TX** | Pro Micro RX (D0) |
| **RX** | Meio do divisor (1 kΩ do TX do Pro Micro, 2 kΩ ao GND) |
| **GND** | GND |

Coloque **100 µF** entre 3,3 V e GND perto do ESP-01: ele puxa picos de ~300 mA ao transmitir.

### Microfone MAX4466

| Pino | Liga em |
|------|---------|
| VCC | **3,3 V** (mais limpo que o 5 V dos LEDs) |
| GND | GND |
| OUT | A0 |

O trimpot atrás da placa é o ganho. Comece no meio; se o VU ficar sempre cheio, gire para menos. O resto o firmware ajusta sozinho (ganho automático) e pela **Sensibilidade** na página.

### Botão TS-F007

Um terminal no **D7**, o outro no **GND**. Em botão de 4 pernas, use duas pernas **diagonais**.

## Alimentação (importante)

Cada LED WS2812B puxa até **60 mA** em branco total. **200 LEDs = 12 A.** O Pro Micro não gera corrente: ele só **repassa** o 5 V que chega no VCC. Então "o Arduino alimenta o tubo" funciona assim: o 5 V entra na cabeça e sai pelo **mesmo XLR** (pino 2) junto com o DATA. Não precisa de fonte separada no tubo, mas o 5 V precisa vir de algum lugar com corrente suficiente.

O firmware limita a corrente com `MAX_MILLIAMPS` (o FastLED reduz o brilho automaticamente quando a cena pediria mais).

| `POWER_FROM_SUPPLY` | De onde vem o 5 V | Limite no firmware | Resultado |
|---------------------|-------------------|--------------------|-----------|
| **0** (padrão) | Só o **USB** do Pro Micro | **350 mA** | Funciona sem nada extra, mas o tubo fica **fraco**. Bom para testar. |
| **1** | **Fonte 5 V** (≥ 5 A; a de 10 A do projeto serve) no VCC | **4000 mA** | Brilho de verdade. |

Com a fonte externa:
- Fio **AWG 18** (ou mais grosso) da fonte até a cabeça e no cabo XLR (pinos 1 e 2).
- XLR barato aguenta uns **5 A**; por isso o limite de 4 A.
- Em brilho alto, o fim do tubo pode amarelar (queda de tensão). Se acontecer, leve **+5 V e GND** também à **ponta final** do tubo.
- Para gravar com a fonte ligada, tudo bem se a sua placa tem o diodo entre USB e VCC (ver [22-MANUAL-MONTAGEM.md](22-MANUAL-MONTAGEM.md)). Na dúvida, desligue a fonte enquanto o USB estiver conectado.

## XLR

Mesma pinagem do resto do projeto ([16-XLR-CONECTORES.md](16-XLR-CONECTORES.md)):

| Pino | Sinal |
|------|-------|
| 1 | GND (shell também) |
| 2 | +5 V |
| 3 | DATA (D5 → 470 Ω) |

Etiquete o cabo `5V PIXEL — NÃO É ÁUDIO` e nunca ligue em mesa com phantom power.

## Upload do firmware

### Pro Micro
1. Arduino IDE → Gerenciador de Bibliotecas → **FastLED**.
2. Placa **Arduino Leonardo** (ou "SparkFun Pro Micro 5V/16MHz").
3. Abrir `firmware/cabeca-tubo-promicro/cabeca-tubo-promicro.ino`, ajustar `POWER_FROM_SUPPLY`, `LED_TYPE`, `COLOR_ORDER`.
4. Upload. Abrir o Serial Monitor (115200, fim de linha "Nova linha") e digitar `n` para ver o padrão mudar. Sem ESP-01 tudo funciona pelo USB.

### ESP-01
1. Precisa de um **adaptador USB para ESP-01** (com chave PROG/UART ou GPIO0 no GND).
2. Arduino IDE → URL de placas adicionais: `https://arduino.esp8266.com/stable/package_esp8266com_index.json` → instalar **esp8266**.
3. Placa **Generic ESP8266 Module**, Flash Size **1MB (FS: none)**.
4. Opcional: preencher `DEFAULT_SSID` / `DEFAULT_PASS`. Pode deixar vazio e configurar pela página.
5. Upload, depois soldar/encaixar o ESP-01 na cabeça.

## Usar

1. Ligar a cabeça. Sem rede configurada, o ESP-01 cria o Wi-Fi **Light-Tubo** (senha `luz12345`).
2. No celular, entrar nessa rede e abrir **http://192.168.4.1**.
3. Para usar na rede de casa: seção **Wi-Fi** da página → nome e senha → salvar. O ESP-01 reinicia e passa a responder em **http://light.local** (ou no IP que o roteador mostrar; o IP também aparece no Serial Monitor do Pro Micro como `#IP ...`). Se a rede sumir, ele volta a criar o **Light-Tubo**.

### Padrões

| # | Nome | Usa microfone |
|---|------|---------------|
| 0 | Cor sólida | |
| 1 | Arco-íris | |
| 2 | Cometa | |
| 3 | Ondas (manchas de larguras diferentes) | |
| 4 | Estrelas | |
| 5 | Fogo | |
| 6 | VU — barra do centro para as pontas | sim |
| 7 | Pulso na batida (troca de cor a cada batida) | sim |
| 8 | Cometas na batida | sim |
| 9 | Arco-íris no som (brilho pelo volume) | sim |

**Auto:** troca de padrão sozinho a cada 32 batidas (ou 45 s sem música).

A última configuração fica salva na EEPROM e volta ao religar.

### Botão

| Ação | Efeito |
|------|--------|
| Clique | Próximo padrão (se desligado, liga) |
| Segurar ~1 s | Liga / desliga |

## Protocolo Pro Micro ↔ ESP-01

UART **115200**, texto, uma linha por comando. O mesmo vale pelo **USB** do Pro Micro (Serial Monitor).

| Comando | Significado |
|---------|-------------|
| `o0` / `o1` | Desliga / liga |
| `t` | Alterna liga/desliga |
| `m<n>` | Padrão n (0–9) |
| `n` / `p` | Próximo / anterior |
| `b<0-255>` | Brilho |
| `h<0-255>` | Cor (matiz) |
| `c<0-255>` | Saturação (0 = branco) |
| `s<0-255>` | Velocidade |
| `g<0-255>` | Sensibilidade do microfone |
| `a0` / `a1` | Auto desligado / ligado |
| `?` | Pede o estado |

Respostas do Pro Micro:
- `S on,modo,brilho,cor,sat,vel,sens,auto,qtdPadrões` a cada mudança e a cada 2 s.
- `L<0-255>` nível do microfone, 10× por segundo.

**Controle de fluxo:** enquanto o Pro Micro envia os 200 LEDs (~6 ms) as interrupções ficam desligadas e a UART perderia bytes. Por isso ele manda `>` logo depois de cada atualização (a cada ~40 ms) e escuta por 4 ms; o ESP-01 só transmite ao receber `>`. Linhas que começam com `#` são informativas (ex.: `#IP 192.168.1.50`).

## Lista de material

| Qtd | Item |
|-----|------|
| 1 | Pro Micro 5 V / 16 MHz |
| 1 | ESP-01 (ou ESP-01S) + adaptador USB para gravar |
| 1 | Módulo AMS1117-3.3 |
| 1 | MAX4466 (ou MAX9814) |
| 1 | Botão TS-F007 |
| 1 | XLR 3 pinos fêmea de painel |
| 1 | Borne / jack DC para a fonte 5 V (se usar fonte) |
| 1 | 470 Ω (DATA) |
| 1 | 1 kΩ + 1 2 kΩ (divisor RX do ESP) |
| 3 | 10 kΩ (RST, GPIO0, GPIO2 do ESP — o ESP-01S já tem) |
| 1 | 1000 µF 10 V+ (barramento 5 V) |
| 1 | 100 µF (3,3 V do ESP) |
