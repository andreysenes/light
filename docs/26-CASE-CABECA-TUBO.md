# Case 3D da cabeça do tubo

Caixa impressa em **2 peças** (base + tampa) para a [cabeça do tubo](24-CABECA-TUBO.md). As medidas das peças estão em [25-CABECA-TUBO-PINAGEM-CASE.md](25-CABECA-TUBO-PINAGEM-CASE.md).

| Arquivo | O que é |
|---------|---------|
| [`hardware/cabeca-tubo/case_cabeca_tubo.scad`](../hardware/cabeca-tubo/case_cabeca_tubo.scad) | Modelo paramétrico (OpenSCAD) |
| `hardware/cabeca-tubo/stl/case_base.stl` | Base, já na posição de impressão |
| `hardware/cabeca-tubo/stl/case_tampa.stl` | Tampa, já virada para imprimir (face de fora na mesa) |
| `hardware/cabeca-tubo/export-stl.sh` | Gera os STL de novo depois de mudar uma medida |

![Montagem, vista da frente](../hardware/cabeca-tubo/montagem-frente.png)
![Montagem, vista do fundo](../hardware/cabeca-tubo/montagem-fundo.png)

## Tamanho

| | Medida |
|--|--------|
| Externo | **182 × 106 × 50,4 mm** (base 47,4 + tampa 3) |
| Interno | 176 × 100 × 45 mm |
| Paredes | 3 mm (laterais) · 2,4 mm (chão) · 3 mm (tampa) |

Cabe em mesa de impressão de 220 × 220 mm.

## Disposição

```
                         FUNDO  (IEC C14 + fusível, ventilação em cima da fonte)
  ┌──────────────────────────────────────────┬───────────────────────────┐
  │                                          │ ◯        [ IEC ]       ◯ │
  │            FONTE 5 V 10 A                │                           │
  │            (encaixada no berço,          │  ESP-01   ┌─────────────┐ │
  │ ventil.     sem parafuso)                ║  em pé    │ Pro Micro   │═│ ← janela USB
  │ lateral                      borneira ►  ║  na guia  └─────────────┘ │
  │                                          │                           │
  ├──────────────────────────────────────────┘          ╭──XLR──╮        │
  │  (mic)            (botão)                            ╰───────╯        │
  └───────────────────────────────────────────────────────────────────────┘
       FRENTE:  MIC · MODO · XLR OUT "5V PIXEL - NAO E AUDIO"
```

| Onde | O quê | Detalhe |
|------|-------|---------|
| Esquerda, encostada no fundo | **Fonte** | Berço com folga de 0,4 mm (111,2 × 80,4) e paredes de 8 mm. O lado da borneira fica aberto para os fios. Duas nervuras na tampa encostam na tampa da fonte (0,3 mm de folga) e seguram ela no lugar |
| Frente, esquerda | **Microfone** | Grade de 7 furos Ø 1,5. Dois postes com furo Ø 1,6 para parafuso **M2** auto-atarraxante; a cápsula fica a 0,5 mm da parede |
| Frente, meio | **Botão** | Furo Ø 4 para o domo. Por dentro tem um rebaixo que deixa a parede com 1,2 mm, aí o domo sobressai ~1,4 mm. Uma moldura de 7,4 × 7,4 segura o corpo do botão: prenda com uma gota de cola quente |
| Frente, direita | **XLR macho** | Furo Ø 19 + 2 × Ø 3,2 (M3). Flange do lado de fora |
| Fundo, direita | **Entrada IEC** | Recorte 27,3 × 31,1 (orelhas na horizontal) + 2 × Ø 3,2 (M3). Flange do lado de fora |
| Direita, meio | **Pro Micro** | Plataforma estreita (as pernas e fios das bordas ficam livres embaixo), batente atrás e trilhos dos lados. O USB fica rente à **janela de 11 × 7,5 mm** na lateral direita, para regravar sem abrir a caixa. Prenda com cola quente |
| Entre a fonte e o Pro Micro | **ESP-01** | Dois pilares com ranhura de 1,4 mm. O ESP-01 entra de cima, em pé, antena para cima, pinos virados para o Pro Micro |
| Solto | AMS1117, capacitores, resistores | Cola quente ou fita dupla-face no chão, perto do ESP-01 |

## Peças de fixação

| Qtd | Item | Onde |
|-----|------|------|
| 4 | Insert térmico **M3** (Ø 4 × 6 mm) | Bosses da tampa |
| 4 | Parafuso **M3 × 8** cabeça chata (escareado) | Tampa |
| 4 | Parafuso **M3 × 10** + porca | XLR (2) e IEC (2) |
| 2 | Parafuso **M2 × 5** auto-atarraxante | Microfone |
| — | Cola quente | Botão, Pro Micro, ESP-01, AMS1117 |
| 4 | Pé de borracha adesivo | Embaixo da base |

Sem inserts: troque `insert_d = 4.0` por `2.6` no `.scad` e use parafuso M3 auto-atarraxante direto no plástico.

## Impressão

| | Base | Tampa |
|--|------|-------|
| Material | **PETG** (aguenta o calor da fonte melhor que PLA) | PETG |
| Posição | Chão na mesa, aberta para cima (como no STL) | Face de fora na mesa, nervuras para cima (como no STL) |
| Camada | 0,2 mm | 0,2 mm |
| Paredes | 3 perímetros | 3 perímetros |
| Preenchimento | 20 % | 20 % |
| Suporte | **Não precisa** (furos das paredes são pequenos ou fazem ponte) | Não |

## Montagem

1. Coloque os **inserts M3** nos 4 bosses com o ferro de solda.
2. Parafuse o **XLR** (frente) e a **IEC** (fundo), com a flange por fora.
3. Prenda o **microfone** nos postes (cápsula virada para a grade) e cole o **botão** na moldura.
4. Encaixe a **fonte** no berço, com a borneira virada para a direita.
5. Ligue a **rede** (IEC → fonte: L marrom, N azul, terra verde/amarelo) com termorretrátil em tudo, **antes** de pôr as placas. Fusível de 2 A na gaveta da IEC.
6. Coloque o **Pro Micro** na plataforma, com o USB encostado na janela, e cole. Encaixe o **ESP-01** na guia.
7. Faça as ligações de baixa tensão do [doc 24](24-CABECA-TUBO.md). Deixe os fios da rede longe dos fios de 5 V e do microfone.
8. Teste com a caixa aberta (V.ADJ da fonte em 5,0–5,1 V) e depois parafuse a tampa.

## Ajustar

Tudo no topo de `case_cabeca_tubo.scad`. Depois rode `./export-stl.sh` (precisa do OpenSCAD 2021 ou mais novo).

| Variável | Para quê |
|----------|----------|
| `xlr_screw_dist` | Distância entre os furos do XLR. Está com **27 mm, medido pela foto**: confira antes de imprimir |
| `iec_screw_dist` | Distância entre os furos da IEC. Está com **40 mm, medido pela foto**: confira antes de imprimir |
| `btn_wall_left` | Quanto o domo do botão sobressai (menos parede = mais domo) |
| `folga` | Folga do berço da fonte (0,4 mm). Aumente se a sua impressora "engorda" as peças |
| `insert_d` | 4,0 para insert térmico, 2,6 para parafuso auto-atarraxante |

Para ver as peças dentro da caixa, abra o `.scad` no OpenSCAD com `PART = "montagem"` (padrão).
