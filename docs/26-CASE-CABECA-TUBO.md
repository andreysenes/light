# Case 3D da cabeça do tubo

Caixa impressa para a [cabeça do tubo](24-CABECA-TUBO.md), **toda sem parafuso**: as peças ficam presas por encaixes, travas e pinos impressos. As medidas das peças estão em [25-CABECA-TUBO-PINAGEM-CASE.md](25-CABECA-TUBO-PINAGEM-CASE.md).

| Arquivo | O que é |
|---------|---------|
| [`hardware/cabeca-tubo/case_cabeca_tubo.scad`](../hardware/cabeca-tubo/case_cabeca_tubo.scad) | Modelo paramétrico (OpenSCAD) |
| `hardware/cabeca-tubo/stl/case_base.stl` | Base, já na posição de impressão |
| `hardware/cabeca-tubo/stl/case_tampa.stl` | Tampa com mic e botão, já virada para imprimir (face de fora na mesa) |
| `hardware/cabeca-tubo/stl/case_pinos.stl` | 6 pinos de trava (XLR e IEC, com reserva) + 2 linguetas do botão |
| `hardware/cabeca-tubo/export-stl.sh` | Gera os STL de novo depois de mudar uma medida |

![Montagem, vista da frente](../hardware/cabeca-tubo/montagem-frente.png)
![Montagem, vista do fundo](../hardware/cabeca-tubo/montagem-fundo.png)
![Tampa por dentro: mic e botão](../hardware/cabeca-tubo/tampa-por-dentro.png)

## Tamanho

| | Medida |
|--|--------|
| Externo | **182 × 106 × 50,4 mm** (base 47,4 + tampa 3) |
| Interno | 176 × 100 × 45 mm |
| Paredes | 3 mm (laterais) · 2,4 mm (chão) · 3 mm (tampa) |

Cabe em mesa de impressão de 220 × 220 mm.

## Como cada peça fica presa (sem parafuso)

| Peça | Onde | Como fica presa |
|------|------|-----------------|
| **Tampa** | Em cima | Aba que entra por dentro das paredes + **6 travas** (2 na frente, 2 em cada lateral) que clicam em janelas das paredes. Para abrir, empurre o dente de cada trava pela janela com uma chave de fenda pequena e levante |
| **Fonte** | Esquerda, no fundo | **Berço** com folga de 0,4 mm (111,2 × 80,4) e paredes de 8 mm. A tampa tem 2 nervuras que encostam na fonte (0,3 mm de folga) e não deixam ela sair do berço. O lado da borneira fica aberto para os fios |
| **Microfone** | Tampa, frente direita | A cápsula entra num rebaixo com grade de 7 furos Ø 1,5. A placa encosta em 4 batentes e **2 travas** seguram ela pelos lados compridos. Os pinos VCC/GND/OUT ficam livres |
| **Botão** | Tampa, ao lado do mic | O corpo entra num rebaixo de 7,4 × 7,4 (a tampa fica com 1,2 mm ali, aí o domo sobressai ~1,4 mm). Uma **lingueta impressa** desliza por 2 túneis por baixo do botão e empurra ele contra a tampa. Ela tem 3,2 mm de largura e passa entre as pernas |
| **XLR macho** | Frente, direita | Furo Ø 19 com a flange por fora. **2 pinos de trava** impressos passam pela flange e pela parede e clicam do lado de dentro |
| **Entrada IEC** | Fundo, direita | Recorte 27,3 × 31,1 (orelhas na horizontal) com a flange por fora. **2 pinos de trava** (mais compridos) nas orelhas |
| **Pro Micro** | Direita, meio | Plataforma estreita (as pernas e fios das bordas ficam livres embaixo) e trilhos dos lados. Encaixe o USB na **janela de 11 × 7,5 mm** da lateral e abaixe a outra ponta até a **trava** de trás clicar por cima da placa. Dá para regravar pelo USB sem abrir a caixa |
| **Adaptador ESP-01 5 V** (com o ESP-01S) | Frente, entre a fonte e o XLR | **Berço** com 4 cantoneiras (a placa apoia a 3 mm do chão, com folga para as soldas) e **2 travas** nos lados compridos que clicam por cima da placa. As bordas curtas ficam livres: a barra de 4 pinos fica virada para o fundo. A antena fica para cima, a ~20 mm da borneira, e a tampa ainda passa 14 mm acima do ESP-01S |

### Pinos de trava

Pino com cabeça redonda por fora e ponta partida com um dente cônico. Empurre de fora para dentro: as duas pernas fecham, passam pelo furo Ø 3,2 e abrem atrás da parede. Para tirar, aperte as pernas por dentro com um alicate de bico.

| Pino | Aperta | Qtd no STL |
|------|--------|-----------|
| Curto | flange do XLR (2,3) + parede (3) | 3 (1 reserva) |
| Comprido | orelha da IEC (5,3) + parede (3) | 3 (1 reserva) |

Se preferir comprar pronto: **rebite plástico de pressão** (push rivet) de 3 mm também serve.

## Impressão

| | Base | Tampa | Pinos e linguetas |
|--|------|-------|-------------------|
| Material | **PETG** (aguenta o calor da fonte melhor que PLA, e as travas dobram sem quebrar) | PETG | PETG |
| Posição | Chão na mesa (como no STL) | Face de fora na mesa, travas para cima (como no STL) | Lado chato na mesa (como no STL) |
| Camada | 0,2 mm | 0,2 mm | **0,12 mm** |
| Paredes | 3 perímetros | 3 perímetros | 100 % preenchimento |
| Preenchimento | 20 % | 20 % | — |
| Suporte | Não precisa | Não precisa | Não precisa |

## Montagem

1. Encaixe o **XLR** (frente) e a **IEC** (fundo) com a flange por fora e trave cada um com os 2 pinos.
2. Encaixe a **fonte** no berço, com a borneira virada para a direita.
3. Ligue a **rede** (IEC → fonte: L marrom, N azul, terra verde/amarelo) com termorretrátil em tudo, **antes** de pôr as placas. Fusível de 2 A na gaveta da IEC.
4. Encaixe o **Pro Micro** (USB na janela, depois abaixe até a trava clicar) e aperte o **adaptador ESP-01 5 V** (já com o ESP-01S) no berço até as travas clicarem.
5. Na **tampa**: aperte o **microfone** até as travas clicarem (cápsula para a grade). Coloque o **botão** no rebaixo e passe a **lingueta** pelos túneis.
6. Faça as ligações de baixa tensão do [doc 24](24-CABECA-TUBO.md). Deixe **~15 cm de folga** nos fios do mic e do botão, para abrir a tampa e virar ela de lado. Mantenha os fios da rede longe dos fios de 5 V e do microfone.
7. Teste com a caixa aberta (V.ADJ da fonte em 5,0–5,1 V) e depois feche: encaixe a aba e aperte até as 6 travas clicarem.

## Ajustar

Tudo no topo de `case_cabeca_tubo.scad`. Depois rode `./export-stl.sh` (precisa do OpenSCAD 2021 ou mais novo).

| Variável | Para quê |
|----------|----------|
| `xlr_pin_dist` | Distância entre os furos do XLR. Está com **27 mm, medido pela foto**: confira antes de imprimir |
| `iec_pin_dist` | Distância entre os furos da IEC. Está com **40 mm, medido pela foto**: confira antes de imprimir |
| `iec_ear_t` | Espessura da orelha da IEC (usada no comprimento do pino comprido). Está com 5,3 mm (espessura da flange) |
| `btn_fit`, `lid_skin` | Rebaixo do botão e quanto o domo sobressai |
| `tab_bump`, `tab_t` | Força das travas da tampa (dente maior ou trava mais grossa = mais duro) |
| `folga` | Folga do berço da fonte (0,4 mm). Aumente se a sua impressora "engorda" as peças |
| `adp_l`, `adp_w` | Tamanho da placa do adaptador ESP-01 5 V (26 × 20, **estimado**): meça a sua antes de imprimir |

Para ver as peças dentro da caixa, abra o `.scad` no OpenSCAD com `PART = "montagem"` (padrão). `MOSTRAR_TAMPA = true` mostra a tampa por cima.

> **Ainda não medido com paquímetro:** distância dos furos do XLR e da IEC, o tamanho do adaptador ESP-01 5 V, e a posição exata das pernas do botão. Se as pernas baterem na lingueta, estreite `strip_w`.
