# Cabeça do tubo — Pro Micro + ESP-01 + microfone + botão

Cabeça simples que **sozinha** controla o tubo WS2812B de **4 m (200 LEDs)**: recebe comandos da **página web** (ESP-01), ouve o ambiente pelo **microfone** (batida e volume) e troca de padrão pelo **botão**. A saída para o tubo é um **XLR 3 pinos**.

| Peça | Função |
|------|--------|
| **Pro Micro 5 V** (ATmega32U4) | Cérebro: gera os padrões, lê microfone e botão, manda DATA ao tubo |
| **ESP-01** (ESP8266) | Wi-Fi + página web de controle → comandos pela UART |
| **MAX4466** (microfone com amplificador) | Nível de som e detecção de batida |
| **TS-F007** (botão tátil) | Clique = próximo padrão · segurar = liga/desliga |
| **XLR 3 pinos macho** (painel) | 1 = GND · 2 = +5 V · 3 = DATA |
| **Tubo WS2812B** 5 V, 50 LED/m, 4 m | 200 pixels |
| **AMS1117-3.3** (módulo) | 3,3 V para ESP-01 e microfone |
| **Fonte SMPS 5 V 10 A 50 W** (100–240 V) | Energia de tudo, incluindo o tubo pelo XLR |

> **Microfone:** **MAX4466** (saída analógica, confirmado). Um MAX9814 também serviria, ligado do mesmo jeito.
>
> **Tipo de LED:** **WS2812B** (confirmado). Se as cores saírem trocadas (vermelho no lugar de verde), mude `COLOR_ORDER` para `RGB`.

Firmware:
- [firmware/cabeca-tubo-promicro/](../firmware/cabeca-tubo-promicro/)
- [firmware/cabeca-tubo-esp01/](../firmware/cabeca-tubo-esp01/)

Pinagem física e medidas para o case 3D: [25-CABECA-TUBO-PINAGEM-CASE.md](25-CABECA-TUBO-PINAGEM-CASE.md)
Case 3D (STL para imprimir): [26-CASE-CABECA-TUBO.md](26-CASE-CABECA-TUBO.md)

---

## Diagrama

```
                         ┌──────────────────────── CABEÇA ─────────────────────────┐
 SMPS 5V 10A V+ ─────┬──┼──► VCC Pro Micro                                         │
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

### Fonte: SMPS 100–240 V → 5 V 10 A 50 W

É a fonte "colmeia" de caixa metálica com borneira. Ela fica **dentro da cabeça** (ou presa nela) e alimenta tudo: Pro Micro, ESP-01, microfone e o tubo pelo XLR.

```
 Tomada ── cabo com terra ──► [interruptor] ──► [fusível 2 A] ──► L  ┐
                                                              N  ├─ SMPS 5 V 10 A
                                                              ⏚  ┘   (borneira)
                                                                     │
                                         V+ ──┬── VCC Pro Micro      │
                                              ├── AMS1117-3.3 → ESP-01, MAX4466
                                              ├── [1000 µF]
                                              └── XLR pino 2 ──► tubo
                                         V− ──┴── GND comum → XLR pino 1 + shell
```

| Borne da fonte | Liga em |
|----------------|---------|
| **L** | Fase da tomada, passando por **fusível 2 A** (e interruptor, se quiser) |
| **N** | Neutro |
| **⏚ / FG** | Terra da tomada (fio verde/amarelo). Prende também a caixa, se for metálica |
| **V+** (+V) | Barramento +5 V |
| **V−** (COM / −V) | GND comum |
| **V.ADJ** (trimpot) | Ajustar para **5,0–5,1 V** com multímetro, sem carga, antes de ligar a placa |

Cuidados:
- O lado **L/N é tensão de rede (127/220 V)**. Ligue os fios com a fonte **fora da tomada**, use terminal ou estanho + termorretrátil, e feche a tampa antes de testar. Se tiver dúvida, peça ajuda a um eletricista.
- Fontes desse tipo antigas têm chave **110/220 V** na lateral. Se a sua tiver, coloque na tensão da sua tomada. A do anúncio (100–240 V) é automática.
- Fio **AWG 18** (ou mais grosso) do V+/V− até a cabeça e no cabo XLR (pinos 1 e 2).
- A fonte esquenta com carga alta: deixe a grade/ventilação livre.

### Limite de corrente no firmware

| Ajuste no `.ino` | Ligação | Limite | Para quê |
|------------------|---------|--------|----------|
| `POWER_FROM_SUPPLY 1` (padrão) | Fonte → cabeça → XLR → tubo | **4 A** | XLR barato aguenta uns 5 A. Brilho bom para efeitos. |
| `POWER_FROM_SUPPLY 1` + `TUBE_END_INJECTION 1` | Igual, **mais** um par AWG 18 levando V+/V− da fonte direto à **ponta final** do tubo | **8 A** | Branco forte sem esquentar o XLR nem amarelar o fim do tubo. Fica 20 % abaixo dos 10 A da fonte. |
| `POWER_FROM_SUPPLY 0` | Só USB do Pro Micro, sem fonte | **350 mA** | Teste na bancada. Tubo bem fraco. |

Os 10 A da fonte não chegam aos 12 A de 200 LEDs em branco total, mas o limite no firmware garante que isso nunca aconteça.

### USB + fonte ao mesmo tempo

Para gravar com a fonte ligada, tudo bem se a sua placa tem o diodo entre USB e VCC (ver [22-MANUAL-MONTAGEM.md](22-MANUAL-MONTAGEM.md)). Na dúvida, desligue a fonte enquanto o USB estiver conectado.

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
| 1 | XLR 3 pinos macho de painel |
| 1 | **Fonte SMPS 100–240 V → 5 V 10 A 50 W** (já tem) |
| 1 | Porta-fusível + fusível **2 A** retardo (lado da rede) |
| 1 | Cabo de força com terra (ou conector C14 de painel) + interruptor opcional |
| 1 | 470 Ω (DATA) |
| 1 | 1 kΩ + 1 2 kΩ (divisor RX do ESP) |
| 3 | 10 kΩ (RST, GPIO0, GPIO2 do ESP — o ESP-01S já tem) |
| 1 | 1000 µF 10 V+ (barramento 5 V) |
| 1 | 100 µF (3,3 V do ESP) |
