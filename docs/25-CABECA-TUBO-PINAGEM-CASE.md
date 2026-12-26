# Cabeça do tubo — pinagem física e medidas para o case 3D

O case pronto está em [26-CASE-CABECA-TUBO.md](26-CASE-CABECA-TUBO.md). Ele é **todo sem parafuso** (encaixes, travas e pinos impressos), em **dois andares** (fonte embaixo, componentes numa prateleira em cima), com microfone e botão **na tampa**. As sugestões "Para o case" abaixo são as ideias iniciais; o doc 26 manda.

Referência para desenhar o case da [cabeça do tubo](24-CABECA-TUBO.md): **onde fica cada pino em cada placa**, que fio sai de onde, e **as medidas** de cada peça. As ligações elétricas (o que liga em quê) continuam no doc 24; aqui está o lado mecânico.

Modelos 3D simplificados de todas as peças: [`hardware/cabeca-tubo/componentes.scad`](../hardware/cabeca-tubo/componentes.scad) (`use <componentes.scad>` no arquivo do case — `use`, não `include`, para não desenhar a vitrine junto — e chame `pro_micro()`, `esp01()`, `max4466()`, `btn_tsf007()`, `xlr_macho_painel()`, `xlr_recorte()`, `adaptador_esp01()`, `smps_5v10a()`, `smps_berco()`, `iec_c14_fusivel()`, `iec_recorte()`).

![Peças](../hardware/cabeca-tubo/vitrine.png)

> **Precisão:** medidas em **negrito com ✓** foram lidas do paquímetro (fotos de dez/2026). As marcadas com **≈** vieram de foto com régua (erro de ~1 a 2 mm). As outras são de padrão do módulo e conferem com as fotos. O que ainda falta medir está no fim.

---

## Resumo das medidas

| Peça | C × L × A (mm) | Fixação | Observação para o case |
|------|----------------|---------|------------------------|
| **Pro Micro** | 33 × 18 × 1,6 (PCB) · ~4,5 com USB | Sem furos → trilho/encaixe nas bordas | micro-USB sai **1,2 mm** da borda: deixar abertura para regravar |
| **ESP-01** | 24,8 × 14,3 × 1 (PCB) · header 2×4 por baixo (~8,5 mm) | Encaixe no header (soquete 2×4 fêmea) | Antena (lado sem pinos) **longe da fonte metálica** |
| **MAX4466** (GY roxo) | ≈ 20 × 13,5 × 1,6 · cápsula Ø 9,7 × 6,7 | 2 furos Ø ≈ 2,1 (M2), ≈ 9 mm entre centros | Cápsula encostada num furo/grade no painel |
| **Botão TS-F007** | corpo ≈ 7 × 7 · altura total ≈ 6,6 · domo Ø ≈ 3,5 | 4 pernas dobradas → solda fio; prender por trás | Furo no painel **Ø 4,0** para o domo passar |
| **XLR macho painel** | flange ≈ 34 × 20 × **2,3 ✓** · corpo **Ø 18,0 ✓** · flange + corpo **20,3 ✓** | 2 parafusos M3, ≈ 27 mm entre centros | Furo **Ø 19,0** + 2× Ø 3,2 · reservar **~35 mm** atrás do painel (corpo + solda + curva do cabo) |
| **Adaptador ESP-01 5 V** (com ESP-01S) | ≈ 26 × 20 × 1,6 (placa) · ≈ 15 de altura com o ESP-01S deitado em cima | Berço com travas na prateleira do andar de cima | Não fotografado: **medir** · barra de 4 pinos numa borda curta |
| **Fonte SMPS 5 V 10 A 50 W** | **110,8 ✓** (total, com borneira) × **80,0 ✓** × **35 ✓** · tampa ≈ 94 de comprimento | **Encaixe na base do case** (sem parafuso) | Peça maior, define o tamanho do case · ventilação + acesso à borneira |
| **Entrada AC IEC C14 com fusível** | corpo que entra no painel **30,5 × 26,7 ✓** (26,7 no eixo das orelhas) · flange ≈ 49 com orelhas × **5,3 ✓** · profundidade total **21,6 ✓** | 2 parafusos M3, ≈ 40 mm entre centros | Recorte **31,1 × 27,3** · fusível **2 A** na gaveta |

---

## Pro Micro 5 V

Vista de cima (componentes para cima), **USB à direita**:

```
          D9  D8  D7  D6  D5  D4  D3  D2  GND GND RX1 TX0
          ●   ●  [●]  ●  [●]  ●   ●   ●  [●]  ●  [●] [●]
        ┌────────────────────────────────────────────────┐
        │  Pro Micro                ATmega32U4      ┌──┐ │
        │                                           │USB│═  ← micro-USB
        │                                           └──┘ │
        └────────────────────────────────────────────────┘
          ●   ●   ●   ●  [●]  ●   ●   ●  [●]  ●   ●   ●
          D10 D16 D14 D15 A0  A1  A2  A3 VCC RST GND RAW
                                                  [●] = usado
```

| Pino | Fileira / posição (da esquerda, USB à direita) | Liga em | Sugestão de cor |
|------|-----------------------------------------------|---------|-----------------|
| **D7** | cima, 3º | Botão | branco |
| **D5** | cima, 5º | XLR pino 3 (DATA), fio direto | verde |
| **GND** | cima, 9º (ou 10º) | GND comum | preto |
| **RX1 (D0)** | cima, 11º | TX do ESP-01 | amarelo |
| **TX0 (D1)** | cima, 12º (junto do USB) | RX do adaptador ESP-01 5 V | laranja |
| **A0** | baixo, 5º | OUT do MAX4466 | azul |
| **VCC** | baixo, 9º | +5 V da fonte | vermelho |

Para o case: os fios saem **dos dois lados longos**. O lado de cima (D5/D7/RX/TX) vai para XLR, botão e ESP-01; o lado de baixo (A0/VCC) vai para microfone e alimentação. Deixe **~8 mm livres** em cada lado longo para os fios dobrarem. O **USB** precisa de uma janela no case (≈ 11 × 7 mm) ou de acesso tirando a tampa.

## ESP-01

Vista de cima (lado do chip), **antena para a direita**, pinos à esquerda:

```
   ┌────────────────────────────────────┐
   │ TX  ●  ● GND                       │
   │ EN  ●  ● GPIO2       [chip]     ≈≈ │ ← antena
   │ RST ●  ● GPIO0                  ≈≈ │
   │ VCC ●  ● RX                        │
   └────────────────────────────────────┘
    borda   interna
```

O ESP-01S encaixa no soquete 2×4 do **adaptador ESP-01 5 V** (regulador + conversor de nível). Os fios saem da barra de 4 pinos do adaptador:

| Pino do adaptador | Liga em |
|-------------------|---------|
| VCC | +5 V |
| GND | GND |
| TX | Pro Micro RX1 |
| RX | Pro Micro TX0 |

Sem AMS1117, divisor ou resistores de 10 kΩ (ver [24-CABECA-TUBO.md](24-CABECA-TUBO.md#sem-resistores-e-capacitores-o-que-se-arrisca)).

> A placa não tem serigrafia dos pinos. VCC e GND ficam em **cantos opostos**. Antes de ligar, confira com multímetro (continuidade): o **GND** do ESP-01 tem continuidade com o GND do seu adaptador USB de gravação.

Para o case: use um **soquete 2×4 fêmea** (dá para tirar o ESP-01 para regravar). Ele fica de pé ou deitado sobre o soquete; a altura total com soquete é ~**17 mm**. Deixe a **antena** perto de uma parede de plástico, **não** colada na fonte metálica.

## Microfone MAX4466 (GY roxo)

Vista de frente (lado da cápsula), cápsula à esquerda, pinos à direita:

```
   ┌────────────────────┐
   │ ◯           ● VCC  │
   │    ╭─────╮         │
   │    │ mic │  ● GND  │
   │    ╰─────╯         │
   │ ◯           ● OUT  │
   └────────────────────┘
   ◯ = furo M2
```

| Pino | Liga em |
|------|---------|
| VCC | 5 V |
| GND | GND |
| OUT | A0 do Pro Micro |

O **trimpot de ganho** fica no **verso** (lado oposto à cápsula). Para o case: a cápsula fica virada para uma **grade de furos** no painel (ex.: 7 furos Ø 1,5 dentro de Ø 8). No case final ele fica na **tampa**, preso por 2 travas que seguram a placa pelos lados compridos. Mantenha o microfone **longe da fonte** (ruído) e de preferência com uma **borracha/EVA** entre a placa e o case para não captar vibração.

## Botão TS-F007

```
   vista de frente           vista de lado
     ┌───────┐                 ┌┐ ╭╮
     │  (●)  │  ← domo        ═╡├─┤│  ← domo (sai pelo painel)
     └───────┘                ═╡├─┤│
    4 pernas por trás          └┘ ╰╯
                            base  capa
```

Use **duas pernas diagonais**: uma no **D7**, outra no **GND**. As pernas vêm dobradas para trás, então solde fios direto nelas.

Para o case: furo **Ø 4,0**; o corpo (≈ 7 × 7) fica num **rebaixo de 7,4 × 7,4** por dentro. No case final ele fica na **tampa**, preso por uma lingueta impressa que desliza por baixo dele. Se preferir um botão maior, imprima uma **tampa/capa** que encaixa no domo.

## XLR 3 pinos macho (painel)

O conector fotografado é **macho** (pinos). Pela convenção do projeto ([16-XLR-CONECTORES.md](16-XLR-CONECTORES.md)) saída = macho, então serve para a saída da cabeça; o cabo até o tubo termina em **fêmea** na ponta da cabeça.

Vista de frente (pinos), trava em cima:

```
          ┌───────── flange ≈ 34 ─────────┐
          │  ◯        ╭───────╮        ◯  │
          │          │ 1     2 │          │   ≈ 20
          │          │    3    │          │
          │           ╰───────╯           │
          └───────────────────────────────┘
          ◯ = M3, ≈ 27 mm entre centros
```

| Pino | Sinal | Na vista de trás (solda) |
|------|-------|--------------------------|
| 1 | GND (e carcaça) | espelhado: 1 fica à **direita** |
| 2 | +5 V | à esquerda |
| 3 | DATA | embaixo |

Os números estão **moldados no plástico azul** atrás, ao lado de cada terminal.

Para o case: o corpo (Ø 18,0) passa por um furo **Ø 19,0** e a flange fica do lado de **fora** do painel, presa por 2 pinos de trava impressos (furos Ø 3,2). Espessura de painel recomendada aqui: **3 mm**. Atrás do painel o corpo ocupa 18 mm e, com os terminais, ~24 mm; com a curva do cabo AWG 18, reserve **~35 mm**. Use `xlr_recorte()` do `.scad` para cortar o painel.

## Fonte SMPS 5 V 10 A

| Parte | Medida |
|-------|--------|
| Comprimento total (chapa da base + borneira) | **110,8 mm ✓** |
| Largura | **80,0 mm ✓** |
| Altura | **35 mm ✓** |
| Tampa perfurada (comprimento) | ≈ 94 mm (proporção na foto) |
| Borneira | 5 bornes na borda curta, ≈ 12 mm |

Para o case:
- **Ventilação:** a tampa é toda furada. Deixe ≥ 5 mm de ar em volta da tampa e uma grade no case em cima ou dos lados da fonte.
- **Borneira acessível** (L, N, ⏚, V−, V+) e o trimpot **V.ADJ** ao lado dela, com uns **25 mm livres** na frente para os fios dobrarem.
- **Fixação: só por encaixe, sem parafuso.** A base do case tem um berço com folga de **0,4 mm** (bolso de **111,2 × 80,4 mm**) e paredes de ~8 mm de altura em volta da chapa da base. Deixe uma abertura no berço do lado da borneira para os fios. A tampa do case encosta na fonte por cima (ou tem 2–3 nervuras que tocam a tampa perfurada) para ela não pular. Use `smps_berco()` do `.scad`.
- Separe o lado da **rede (L/N)** da eletrônica de 5 V com uma paredinha impressa, se der.

## Entrada AC IEC C14 com porta-fusível

É a tomada de painel tipo computador, com a gaveta do fusível em cima ("USE ONLY WITH 250V FUSE"). Coloque nela o fusível **2 A** do doc 24, aí não precisa de porta-fusível separado.

| Terminal atrás | Liga em |
|----------------|---------|
| L (fase, passa pelo fusível) | L da fonte (fio marrom) |
| N | N da fonte (fio azul) |
| ⏚ (pino do meio) | ⏚ / FG da fonte (verde/amarelo) |

Medidas do paquímetro: o corpo que entra no painel mede **30,5 × 26,7 mm** (26,7 no sentido das orelhas); a flange tem **5,3 mm** de espessura; a profundidade total (frente da flange até o fundo do corpo) é **21,6 mm**, então o corpo atrás da flange tem ~16 mm, mais os terminais.

Para o case: recorte retangular **31,1 × 27,3 mm** (corpo + 0,6 mm de folga, o 27,3 no sentido das orelhas) + 2 furos Ø 3,2 a ≈ 40 mm para os pinos de trava, com a gaveta do fusível para **cima** (ou de lado, para dar para tirar). Use `iec_recorte()`. Painel de **3 mm** no lado da rede. O corpo + terminais precisam de **≈ 35 mm** livres atrás do painel (termorretrátil em todos).

## Adaptador ESP-01 5 V (falta medida)

Não fotografado. No `.scad` está com ~26 × 20 mm de placa e ~15 mm de altura total com o ESP-01S (24,8 × 14,3 mm) deitado em cima, encaixado no soquete (estimado) (variáveis `adp_l`, `adp_w`, `adp_total_h`). No case ele fica num berço com travas na prateleira do andar de cima, com as bordas curtas livres para a barra de pinos.

---

## Ideia de disposição

```
         PAINEL FRONTAL                        PAINEL TRASEIRO
   ┌──────────────────────────┐           ┌──────────────────────────┐
   │  [XLR OUT]  (●)  ⠿⠿⠿    │           │  [IEC C14 + fusível]     │
   │             btn  mic     │           │  ▤▤▤ ventilação ▤▤▤      │
   └──────────────────────────┘           └──────────────────────────┘

   VISTA DE CIMA (tampa aberta)
   ┌──────────────────────────────────────────────┐
   │ ┌───────────────────────┐  ┌──────────────┐  │
   │ │                       │  │ Pro Micro    │◄─┼─ janela USB
   │ │   FONTE SMPS 5V 10A   │  └──────────────┘  │
   │ │   (111 × 80 × 35)     │  ESP-01 (antena →  │
   │ │                       │       parede)      │
   │ │  borneira ►           │  adaptador ESP-01  │
   │ └───────────────────────┘  mic ─┐            │
   │                    XLR ──┐      │   botão    │
   └──────────────────────────┴──────┴────────────┘
```

Envelope interno aproximado: **≈ 165 × 95 × 45 mm** (fonte de um lado, eletrônica do outro, com folga para ventilar e para os fios da borneira). Fica menor se a eletrônica for por **cima** da fonte numa plaquinha (≈ 135 × 95 × 60 mm), mas aí a fonte esquenta a eletrônica e o microfone pega mais ruído.

## O que ainda falta medir

Já medido com paquímetro: fonte (C × L × A), XLR (Ø do corpo, altura, espessura da flange) e entrada IEC (corpo que entra no painel, profundidade, espessura da flange).

Falta:
1. **XLR:** distância entre os centros dos 2 furos dos parafusos (≈ 27 pela foto).
2. **Entrada IEC:** distância entre os 2 furos (≈ 40).
3. **Botão:** altura total, da base até o topo do domo.
4. **MAX4466:** distância entre os 2 furos.
5. **Adaptador ESP-01 5 V:** C × L da placa e altura total com o ESP-01S encaixado.

Com esses números é só trocar as variáveis no topo de cada módulo em `componentes.scad`.
