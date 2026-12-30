# Cabeça do tubo — ESP32-S3-Zero + microfone + botão

Cabeça que **sozinha** controla o tubo WS2812B de **4 m (200 LEDs)**: uma placa **ESP32-S3** pequena gera os padrões, ouve o ambiente pelo **microfone** (batida e volume), troca de padrão pelo **botão** e serve a **página web** pelo próprio Wi-Fi. A saída para o tubo é um **XLR 3 pinos**.

> **Dez/2026:** a versão anterior usava Pro Micro + ESP-01S + S09. A porta USB do Pro Micro quebrou e a cabeça passou para **uma placa só**. Os firmwares antigos continuam em `firmware/cabeca-tubo-promicro` e `firmware/cabeca-tubo-esp01`, mas não são mais usados.

| Peça | Função |
|------|--------|
| **Waveshare ESP32-S3-Zero** (23,5 × 18 mm, USB-C) | Padrões, microfone, botão, Wi-Fi e página web |
| **MAX4466** (microfone com amplificador) | Nível de som e detecção de batida |
| **SN74AHCT125N** (DIP-14) | Sobe o DATA de 3,3 V para 5 V (o WS2812B precisa disso) |
| **TS-F007** (botão tátil) | Clique = próximo padrão · segurar = liga/desliga |
| **XLR 3 pinos macho** (painel) | 1 = GND · 2 = +5 V · 3 = DATA |
| **Tubo WS2812B** 5 V, 50 LED/m, 4 m | 200 pixels |
| **Fonte SMPS 5 V 10 A 50 W** (100–240 V) | Energia de tudo, incluindo o tubo pelo XLR |

Firmware: [firmware/cabeca-tubo-esp32/](../firmware/cabeca-tubo-esp32/)
Pinagem física e medidas para o case 3D: [25-CABECA-TUBO-PINAGEM-CASE.md](25-CABECA-TUBO-PINAGEM-CASE.md) · Case: [26-CASE-CABECA-TUBO.md](26-CASE-CABECA-TUBO.md)

---

## Diagrama

```
 SMPS 5V 10A V+ ──┬──────────────► pino 5V do ESP32-S3-Zero
                  └──────────────► XLR pino 2 (+5 V)

        ESP32-S3-Zero
          GPIO4 ───► 74AHCT125 (1A → 1Y) ───► XLR pino 3 (DATA)
          GPIO1 ◄───────────────── OUT MAX4466
          3V3   ─────────────────► VCC MAX4466
          GPIO5 ──── botão ──── GND

 SMPS V− ─── GND comum (placa, mic, botão) ──► XLR pino 1 + shell
                                                  │ cabo XLR
                                                  ▼
                                        Tubo WS2812B 4 m (DIN)
```

Além dos fios: só o 74AHCT125. Nenhum resistor, capacitor ou regulador avulso.

## Pinagem

Vista de cima, USB-C para cima: os pinos `5V`, `GND`, `3V3` e `GPIO1–6` ficam numa lateral; `GPIO7–13`, `TX` e `RX` na outra. Confira a serigrafia da sua placa.

| ESP32-S3-Zero | Liga em | Observação |
|---------------|---------|------------|
| **5V** | +5 V da fonte | Entrada de energia (ligada direto ao USB, sem diodo: ver abaixo) |
| **GND** | GND comum | Fonte, mic, botão, XLR pino 1 |
| **GPIO4** | Pino 2 (1A) do 74AHCT125 | DATA do tubo, sai em 3,3 V |
| **GPIO1** | MAX4466 **OUT** | Precisa ser um pino de ADC1 (GPIO1–10) para funcionar com o Wi-Fi ligado |
| **3V3** | MAX4466 **VCC** | Saída do regulador da placa |
| **GPIO5** | Botão (outro lado no GND) | Pull-up interno |

Para trocar um pino, mude `LED_PIN`, `MIC_PIN` ou `BUTTON_PIN` no topo do `.ino`. Evite GPIO0 (botão BOOT) e GPIO21 (LED RGB da própria placa, que o firmware deixa apagado).

### Microfone MAX4466

VCC no **3V3** da placa (não no 5 V: a saída do mic não pode passar de 3,3 V no pino do ESP32). O trimpot atrás da placa é o ganho: comece no meio; se o VU ficar sempre cheio, gire para menos. O resto o firmware ajusta sozinho (ganho automático e piso de ruído) e pela **Sensibilidade** na página.

### Botão TS-F007

Um terminal no **GPIO5**, o outro no **GND**. Em botão de 4 pernas, use duas pernas **diagonais**.

### DATA: 74AHCT125 (3,3 V → 5 V)

O ESP32 manda o DATA em **3,3 V**, e o WS2812B ligado em 5 V espera pelo menos ~3,5 V para ler "1". O **SN74AHCT125N** é um buffer que lê 3,3 V como "1" e repete o sinal em 5 V, sem inverter. Usa-se só 1 dos 4 canais.

Vista de cima, chanfro/marca à esquerda, pino 1 embaixo à esquerda:

```
        14 13 12 11 10  9  8
        ┌─┴──┴──┴──┴──┴──┴──┴─┐
        ◖                     │
        └─┬──┬──┬──┬──┬──┬──┬─┘
          1  2  3  4  5  6  7
```

| Pino | Nome | Liga em |
|------|------|---------|
| **14** | VCC | **+5 V** |
| **7** | GND | GND |
| **1** | 1OE | **GND** (liga o canal 1; ativo em nível baixo) |
| **2** | 1A | **GPIO4** do ESP32 |
| **3** | 1Y | **XLR pino 3** (DATA do tubo) |
| 4, 10, 13 | 2OE, 3OE, 4OE | +5 V (desliga os canais que sobram) |
| 5, 9, 12 | 2A, 3A, 4A | GND (entradas que sobram não ficam soltas) |
| 6, 8, 11 | 2Y, 3Y, 4Y | Nada |

Use um soquete DIP-14 se puder, para trocar o chip sem dessoldar. Um capacitor de 100 nF entre os pinos 14 e 7, bem perto do chip, é o recomendado pelo fabricante, mas costuma funcionar sem.

**Sem o chip (teste):** ligue o GPIO4 direto no XLR pino 3, com cabo curto (até ~2 m). Se o começo do tubo piscar ou mostrar cores erradas, baixe a fonte para ~4,7 V no trimpot V.ADJ: o limite do WS2812B cai junto (~3,3 V). O brilho cai um pouco. Depois que o chip chegar, volte a fonte para 5,0–5,1 V.

### Sem resistores e capacitores: o que se arrisca

| Peça | O que pode acontecer sem ela | Como reduzir o risco |
|------|------------------------------|----------------------|
| **470 Ω no DATA** | Em cabo longo, piscadas no começo do tubo e, com o tempo, o **primeiro LED pode queimar** (aí o resto do tubo para de receber dados) | Cabo XLR curto. Se o primeiro LED morrer, cortar esse LED fora e emendar |
| **1000 µF no 5 V** | Pico de tensão ao ligar/plugar pode queimar o **primeiro LED** | **Plugue o XLR antes de ligar a fonte e nunca conecte/desconecte o tubo ligado** |

## Alimentação (importante)

Cada LED WS2812B puxa até **60 mA** em branco total. **200 LEDs = 12 A.** A placa não gera corrente: o 5 V da fonte entra na cabeça e sai pelo **mesmo XLR** (pino 2) junto com o DATA. O firmware limita a corrente com `MAX_MILLIAMPS` (o FastLED reduz o brilho automaticamente quando a cena pediria mais).

## Fonte: SMPS 100–240 V → 5 V 10 A 50 W

É a fonte "colmeia" de caixa metálica com borneira. Ela fica **dentro da cabeça** (ou presa nela) e alimenta tudo: a placa ESP32, o microfone e o tubo pelo XLR.

```
 Tomada ── cabo com terra ──► [interruptor] ──► [fusível 2 A] ──► L  ┐
                                                              N  ├─ SMPS 5 V 10 A
                                                              ⏚  ┘   (borneira)
                                                                     │
                                         V+ ──┬── pino 5V do ESP32-S3-Zero │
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
| `POWER_FROM_SUPPLY 0` | Só o USB da placa, sem fonte | **300 mA** | Teste na bancada. Tubo bem fraco. |

Os 10 A da fonte não chegam aos 12 A de 200 LEDs em branco total, mas o limite no firmware garante que isso nunca aconteça.

### USB + fonte: nunca ao mesmo tempo

No ESP32-S3-Zero o pino **5V é ligado direto ao 5 V do USB, sem diodo**. Com a fonte ligada e o USB no computador, a fonte empurra corrente para a porta USB do computador.

**Para gravar ou usar o USB:** desligue a fonte **e desconecte o XLR do tubo** (senão o tubo tenta puxar corrente do USB). Depois de gravar, tire o USB e só então ligue a fonte.

## XLR

Mesma pinagem do resto do projeto ([16-XLR-CONECTORES.md](16-XLR-CONECTORES.md)):

| Pino | Sinal |
|------|-------|
| 1 | GND (shell também) |
| 2 | +5 V |
| 3 | DATA (1Y do 74AHCT125, pino 3) |

Etiquete o cabo `5V PIXEL — NÃO É ÁUDIO` e nunca ligue em mesa com phantom power.

## Gravar o firmware

1. Arduino IDE → Gerenciador de Placas → **esp32** (Espressif Systems), versão 3.x.
2. Gerenciador de Bibliotecas → **FastLED**.
3. Placa **ESP32S3 Dev Module**. Em Ferramentas: **USB CDC On Boot: Enabled**, Flash Size **4MB**.
4. Abrir `firmware/cabeca-tubo-esp32/cabeca-tubo-esp32.ino` e ajustar, se precisar, `POWER_FROM_SUPPLY`, `COLOR_ORDER` e os pinos.
5. **Fonte desligada e XLR do tubo fora**, plugar o USB-C e fazer o upload. Se a porta não aparecer ou o upload falhar: segure o botão **BOOT** da placa, plugue o USB, solte e tente de novo.
6. Serial Monitor (115200, "Nova linha"): aparece `#IP ...`. Digite `n` para trocar o padrão e `?` para ver o estado.

Pela linha de comando: `arduino-cli compile --fqbn esp32:esp32:esp32s3:CDCOnBoot=cdc firmware/cabeca-tubo-esp32` e depois `arduino-cli upload -p <porta> --fqbn esp32:esp32:esp32s3:CDCOnBoot=cdc firmware/cabeca-tubo-esp32`.

## Usar

1. Ligar a cabeça. Sem rede configurada, a placa cria o Wi-Fi **Light-Tubo** (senha `luz12345`).
2. No celular, entrar nessa rede e abrir **http://192.168.4.1**.
3. Para usar na rede de casa: seção **Wi-Fi** da página → nome e senha → salvar. A placa reinicia e passa a responder em **http://light.local** (ou no IP que o roteador mostrar). Se a rede sumir, ela volta a criar o **Light-Tubo**.

A página mostra o estado real: o nível do microfone e as mudanças feitas pelo botão aparecem nela.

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

A última configuração fica salva na flash da placa e volta ao religar.

### Botão

| Ação | Efeito |
|------|--------|
| Clique | Próximo padrão (se desligado, liga) |
| Segurar ~1 s | Liga / desliga |

### Comandos pelo USB

Serial Monitor a 115200, uma linha por comando:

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
| `?` | Mostra o estado (`S on,modo,brilho,cor,sat,vel,sens,auto,qtdPadrões`) |

## Lista de material

| Qtd | Item |
|-----|------|
| 1 | **Waveshare ESP32-S3-Zero** (com os pinos soldados ou para soldar) |
| 1 | MAX4466 — já tem |
| 1 | Botão TS-F007 — já tem |
| 1 | XLR 3 pinos macho de painel — já tem |
| 1 | **Fonte SMPS 100–240 V → 5 V 10 A 50 W** — já tem |
| 1 | Porta-fusível + fusível **2 A** retardo (lado da rede) |
| 1 | Cabo de força com terra (ou conector C14 de painel) + interruptor opcional |
| 1 | Cabo USB-C **de dados** (para gravar) |
| — | Fios AWG 22 (sinais) e AWG 18 (5 V/GND) |
| 1 | **SN74AHCT125N** DIP-14 (+ soquete DIP-14 opcional) |
