# Cabeça do tubo — Pro Micro + ESP-01 + microfone + botão

Cabeça simples que **sozinha** controla o tubo WS2812B de **4 m (200 LEDs)**: recebe comandos da **página web** (ESP-01), ouve o ambiente pelo **microfone** (batida e volume) e troca de padrão pelo **botão**. A saída para o tubo é um **XLR 3 pinos**.

| Peça | Função |
|------|--------|
| **Pro Micro 5 V** (ATmega32U4) | Cérebro: gera os padrões, lê microfone e botão, manda DATA ao tubo |
| **ESP-01S** (ESP8266) | Wi-Fi + página web de controle → comandos pela UART |
| **S09** (buck-boost automático, já no 3,3 V) | Dá 3,3 V ao ESP-01S a partir do 5 V |
| **MAX4466** (microfone com amplificador) | Nível de som e detecção de batida |
| **TS-F007** (botão tátil) | Clique = próximo padrão · segurar = liga/desliga |
| **XLR 3 pinos macho** (painel) | 1 = GND · 2 = +5 V · 3 = DATA |
| **Tubo WS2812B** 5 V, 50 LED/m, 4 m | 200 pixels |
| **Fonte SMPS 5 V 10 A 50 W** (100–240 V) | Energia de tudo, incluindo o tubo pelo XLR |

> **Microfone:** **MAX4466** (saída analógica, confirmado). Um MAX9814 também serviria, ligado do mesmo jeito.
>
> **Tipo de LED:** **WS2812B** (confirmado). Se as cores saírem trocadas (vermelho no lugar de verde), mude `COLOR_ORDER` para `RGB`.

> **Quase sem passivos:** sem AMS1117, adaptador ou resistores; só **1 capacitor de 220 µF** na saída do S09. O ESP-01S precisa de **3,3 V** (5 V queima o chip, o limite é 3,6 V): quem dá isso é o módulo **S09** que já está na bancada, com o capacitor segurando os picos do Wi-Fi. O ESP fala com o Pro Micro por **um fio só** (TX do ESP → RX do Pro Micro), então não há divisor. Veja [o que se arrisca](#sem-resistores-e-capacitores-o-que-se-arrisca) e [o que a página perde com um fio](#um-fio-só-o-que-muda).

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
                      ├──┼──► S09 VIN ── Vout 3,3 V ──┬──► VCC + CH_PD ESP-01S     │
                      │  │                [220 µF]─────┘                            │
                      ├──┼──► VCC MAX4466                                          │
                      └──┼──────────────────────────────────────► XLR pino 2 (+5 V) │
                         │                                                         │
                         │  Pro Micro                                              │
                         │   D5 ────────────────────────────────► XLR pino 3 (DATA)│
                         │   TX (D1)   (sem ligação)                               │
                         │   RX (D0) ◄───────────── TX ESP-01S                     │
                         │   A0 ◄─────────────────── OUT MAX4466                   │
                         │   D7 ──── botão ──── GND                                │
                         │                                                         │
 GND ────────────────────┼── GND comum de tudo ──────────────────► XLR pino 1 + shell│
                         └─────────────────────────────────────────────────────────┘
                                                        │ cabo XLR
                                                        ▼
                                              Tubo WS2812B 4 m (DIN)
```

Além dos fios: S09 e 1× 220 µF.

## Pinagem

| Pro Micro | Liga em | Observação |
|-----------|---------|------------|
| **VCC** | +5 V | Com fonte externa: entrar aqui, **não** no RAW |
| **GND** | GND comum | Fonte, S09, ESP, mic, XLR pino 1 |
| **D5** | XLR pino 3 | DATA do tubo, fio direto |
| **D1 / TX** | **Nada** | Não ligar no RX do ESP: os 5 V podem danificar o ESP |
| **D0 / RX** | ESP-01S **TX** | Direto (3,3 V é lido como nível alto) |
| **A0** | MAX4466 **OUT** | |
| **D7** | Botão (outro lado no GND) | Pull-up interno |

### ESP-01S + S09 (3,3 V)

O **S09** é um módulo buck-boost automático (entrada 2,5–15 V, chip B628) com a ponte de solda no **3,3 V**. **Antes de ligar o ESP**, alimente o S09 pelo 5 V e meça **3,3 V** na saída com o multímetro.

| S09 | Liga em |
|-----|---------|
| **VIN** | +5 V |
| **GND** | GND |
| **Vout+** | VCC e CH_PD (EN) do ESP-01S, mais o **+** do capacitor de 220 µF |

| Pino ESP-01S | Liga em |
|--------------|---------|
| **VCC** | Vout+ do S09 (3,3 V) — **nunca 5 V** |
| **EN / CH_PD** | Vout+ do S09 (3,3 V) |
| **GND** | GND |
| **TX** | Pro Micro RX (D0), direto |
| **RX** | **Nada** (solto) |
| RST, GPIO0, GPIO2 | Livres (o **ESP-01S** já tem pull-ups internos) |

**220 µF 16 V** entre Vout+ e GND, perto do ESP, com a **listra** do capacitor no **GND**: segura os picos de ~300 mA do Wi-Fi e evita reinícios. Deixe os fios entre o S09 e o ESP curtos.

**Não ligue o TX (D1) do Pro Micro direto no RX do ESP.** O sinal é de 5 V e o pino do ESP é de 3,3 V: pode funcionar por um tempo e queimar o ESP. Se um dia quiser a página com estado real, ligue esse fio **com** o divisor (10 kΩ do D1 ao RX, 2× 10 kΩ do RX ao GND) e mude `ESP_ONE_WAY` para `0` nos dois firmwares.

#### Um fio só: o que muda

| Funciona | Não aparece na página |
|----------|------------------------|
| Todos os controles da página (liga/desliga, padrões, brilho, cor, velocidade, sensibilidade, auto) | **Nível do microfone** (a barra some) |
| A configuração fica salva no Pro Micro e no ESP | Mudanças feitas pelo **botão** da cabeça (a página continua mostrando o que foi escolhido nela) |

Como o ESP não ouve o Pro Micro, cada comando vai com número de sequência e checksum e é **repetido 6 vezes** em ~40 ms; o Pro Micro usa só a primeira cópia que chega inteira. O Pro Micro roda a 50 quadros/s nesse modo para ter tempo livre entre as atualizações do tubo. Se a página e o tubo ficarem diferentes (depois de usar o botão), é só tocar de novo no controle na página.

### Microfone MAX4466

| Pino | Liga em |
|------|---------|
| VCC | **5 V** (aceita 2,4–5,5 V) |
| GND | GND |
| OUT | A0 |

O trimpot atrás da placa é o ganho. Comece no meio; se o VU ficar sempre cheio, gire para menos. O resto o firmware ajusta sozinho (ganho automático e piso de ruído) e pela **Sensibilidade** na página. No 5 V ele capta um pouco do ruído dos LEDs; o piso de ruído automático do firmware compensa. Passe o fio do mic longe do fio de 5 V do tubo.

### Botão TS-F007

Um terminal no **D7**, o outro no **GND**. Em botão de 4 pernas, use duas pernas **diagonais**.

### Sem resistores e capacitores: o que se arrisca

| Peça | Situação | O que pode acontecer | Como reduzir o risco |
|------|----------|----------------------|----------------------|
| **AMS1117** | Trocado pelo **S09** | — | Medir 3,3 V no S09 antes de ligar o ESP |
| **Divisor do RX** | Fora, junto com o fio | Sem fio no RX, nenhum | Não ligar D1 direto no RX do ESP |
| **10 kΩ em RST, GPIO0, GPIO2** | Fora | Com ESP-01 antigo (sem "S"), pode não iniciar | Usar **ESP-01S** |
| **Capacitor do ESP** | **220 µF** na saída do S09 | — | — |
| **470 Ω no DATA** | Fora | Normalmente funciona. Em cabo longo pode dar piscadas no começo do tubo e, com o tempo, o **primeiro LED pode queimar** (aí o resto do tubo para de receber dados) | Cabo XLR curto (até ~2 m). Se o primeiro LED morrer, cortar esse LED fora e emendar |
| **1000 µF no 5 V** | Fora | Pico de tensão ao ligar/plugar pode queimar o **primeiro LED** | A fonte SMPS já tem capacitores grandes na saída. **Plugue o XLR antes de ligar a fonte e nunca conecte/desconecte o tubo ligado** |

Resumo: o ESP está protegido (3,3 V do S09 e RX sem ligação). O risco que sobra é o **primeiro LED do tubo**, sem o resistor de 470 Ω e o capacitor de 1000 µF.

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
                                              ├── S09 (3,3 V) → ESP-01S; MAX4466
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
| 3 | DATA (D5, fio direto) |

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
5. Upload, depois tirar o ESP-01S do gravador e ligar na cabeça.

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

**Com um fio (`ESP_ONE_WAY 1`, padrão):** o ESP manda `@<seq 2 dígitos><comando>*<hh>`, onde `hh` é o XOR em hexadecimal dos caracteres entre `@` e `*` (ex.: `@07b120*5A`). Cada linha é repetida 6 vezes a cada 7 ms; o Pro Micro ignora linhas com checksum errado e repetições do mesmo `seq`. O Pro Micro não responde.

**Com dois fios (`ESP_ONE_WAY 0`).** Respostas do Pro Micro:
- `S on,modo,brilho,cor,sat,vel,sens,auto,qtdPadrões` a cada mudança e a cada 2 s.
- `L<0-255>` nível do microfone, 10× por segundo.

**Controle de fluxo (dois fios):** enquanto o Pro Micro envia os 200 LEDs (~6 ms) as interrupções ficam desligadas e a UART perderia bytes. Por isso ele manda `>` logo depois de cada atualização (a cada ~40 ms) e escuta por 4 ms; o ESP-01 só transmite ao receber `>`. Linhas que começam com `#` são informativas (ex.: `#IP 192.168.1.50`).

## Lista de material

| Qtd | Item |
|-----|------|
| 1 | Pro Micro 5 V / 16 MHz |
| 1 | **ESP-01S** + gravador USB para ESP-01 (para o upload) |
| 1 | **S09** buck-boost (ponte no 3,3 V) — já tem |
| 1 | Capacitor **220 µF 16 V** (saída do S09) — já tem |
| 1 | MAX4466 (ou MAX9814) |
| 1 | Botão TS-F007 |
| 1 | XLR 3 pinos macho de painel |
| 1 | **Fonte SMPS 100–240 V → 5 V 10 A 50 W** (já tem) |
| 1 | Porta-fusível + fusível **2 A** retardo (lado da rede) |
| 1 | Cabo de força com terra (ou conector C14 de painel) + interruptor opcional |
| — | Fios AWG 22 (sinais) e AWG 18 (5 V/GND) |
