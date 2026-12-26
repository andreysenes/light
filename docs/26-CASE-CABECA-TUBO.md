# Case 3D da cabeça do tubo

Caixa impressa para a [cabeça do tubo](24-CABECA-TUBO.md), **toda sem parafuso**: as peças ficam presas por encaixes, travas e pinos impressos. As medidas das peças estão em [25-CABECA-TUBO-PINAGEM-CASE.md](25-CABECA-TUBO-PINAGEM-CASE.md).

Ela tem **dois andares**: embaixo fica só a fonte; em cima, numa prateleira de encaixe, ficam o Pro Micro e o ESP-01S. O XLR e a entrada IEC ficam lado a lado na parede direita. O microfone e o botão ficam na tampa. Assim a caixa ocupa menos espaço na mesa.

| Arquivo | O que é |
|---------|---------|
| [`hardware/cabeca-tubo/case_cabeca_tubo.scad`](../hardware/cabeca-tubo/case_cabeca_tubo.scad) | Modelo paramétrico (OpenSCAD) |
| `hardware/cabeca-tubo/stl/case_base.stl` | Base (caixa com as paredes), já na posição de impressão |
| `hardware/cabeca-tubo/stl/case_prateleira.stl` | Prateleira do andar de cima, com os berços do Pro Micro, do ESP-01S, do S09 e do capacitor |
| `hardware/cabeca-tubo/stl/case_tampa.stl` | Tampa com mic e botão, já virada para imprimir (face de fora na mesa) |
| `hardware/cabeca-tubo/stl/case_pinos.stl` | 6 pinos de trava (XLR e IEC, com reserva) + 2 linguetas do botão |
| `hardware/cabeca-tubo/export-stl.sh` | Gera os STL de novo depois de mudar uma medida |

![Corte: fonte embaixo, prateleira e componentes em cima](../hardware/cabeca-tubo/corte-dois-andares.png)
![Montagem, vista da frente](../hardware/cabeca-tubo/montagem-frente.png)
![Montagem, vista do fundo](../hardware/cabeca-tubo/montagem-fundo.png)
![Tampa por dentro: mic e botão](../hardware/cabeca-tubo/tampa-por-dentro.png)

## Tamanho

| | Medida |
|--|--------|
| Externo | **131,2 × 88 × 85,8 mm** (base 82,8 + tampa 3) |
| Interno | 125,2 × 82 × 80,4 mm |
| Andar de baixo | fonte (35 mm) + **5 mm de ar** em cima da tampa perfurada dela |
| Prateleira | 2,4 mm, face de cima a 42,4 mm do chão interno |
| Andar de cima | 38 mm livres até a tampa |
| Paredes | 3 mm (laterais) · 2,4 mm (chão) · 3 mm (tampa) |

Antes era 182 × 106 × 50,4 mm. Agora ocupa ~40 % menos mesa e fica mais alta. Cabe em mesa de impressão de 180 × 180 mm.

A ponta direita da prateleira fica aberta: é um **vão de 29 × 82 mm** em cima da borneira da fonte. Por ali o fio da rede desce da IEC até a fonte e os fios de 5 V sobem. Esse vão também é a chaminé: o ar quente da fonte sobe por ele e sai pelas fendas do fundo, perto do teto.

## Como cada peça fica presa (sem parafuso)

| Peça | Onde | Como fica presa |
|------|------|-----------------|
| **Fonte** | Andar de baixo, encostada na esquerda | Entre as paredes (nervuras de 0,6 mm centram ela) e 2 **batentes** no chão do lado da borneira. Por cima, **4 linguetas** recortadas nas paredes da frente e do fundo clicam na borda da tampa dela quando você empurra a fonte para baixo. Para tirar, puxe a ponta de cada lingueta para fora pela fenda de cima |
| **Prateleira** | Em cima da fonte, com 5 mm de ar | Apoia em **degraus de 45°** nas paredes da frente, do fundo e da esquerda. **4 travas** que sobem da borda clicam em janelas das paredes. Para tirar, empurre o dente de cada trava pela janela com uma chave de fenda pequena |
| **Tampa** | Em cima | Aba que entra por dentro das paredes + **5 travas** (2 na frente, 2 no fundo, 1 na esquerda) que clicam em janelas das paredes. A parede direita não tem trava porque a IEC ocupa o meio dela. Para abrir, empurre o dente de cada trava pela janela e levante |
| **Microfone** | Tampa, frente esquerda | A cápsula entra num rebaixo com grade de 7 furos Ø 1,5. A placa encosta em 4 batentes e **2 travas** seguram ela pelos lados compridos. Os pinos VCC/GND/OUT ficam livres |
| **Botão** | Tampa, ao lado do mic | O corpo entra num rebaixo de 7,4 × 7,4 (a tampa fica com 1,2 mm ali, e o domo sobressai ~0,6 mm). Uma **lingueta impressa** desliza por 2 túneis por baixo do botão e empurra ele contra a tampa. Ela tem 3,2 mm de largura e passa entre as pernas |
| **XLR macho** | Parede direita, andar de cima, ao lado da IEC (metade do fundo) | Furo Ø 19 com a flange por fora e as orelhas na vertical. **2 pinos de trava** impressos passam pela flange e pela parede e clicam do lado de dentro |
| **Entrada IEC** | Parede direita, andar de cima (metade da frente) | Recorte 27,3 × 31,1 (orelhas na horizontal) com a flange por fora, logo em cima do vão dos fios e da borneira da fonte. Os dois conectores ficam na mesma parede, com ~25 mm entre o lado da rede e o do 5 V. **2 pinos de trava** (mais compridos) nas orelhas |
| **Pro Micro** | Prateleira, esquerda | Plataforma estreita e trilhos dos lados. Encaixe o USB na **janela de 11 × 7,5 mm** da parede esquerda e abaixe a outra ponta até a **trava** clicar por cima da placa. Dá para regravar pelo USB sem abrir a caixa |
| **ESP-01S** (24,8 × 14,3) | Prateleira, ao lado do Pro Micro | **Berço** com 4 apoios (fora do chip) e **2 travas** nos lados compridos. Vai virado: chip para baixo, barra 2×4 para cima, e os fios dupont vão direto no Pro Micro. Sem adaptador |
| **S09** (3,3 V do ESP, ~22 × 17, MEDIR) | Prateleira, à direita | **Berço** com 4 apoios e **2 travas** só nos lados compridos (as bordas curtas têm os furos VIN/Vout). VIN no 5 V do Pro Micro, Vout+ no 3V3 e no CH_PD do ESP |
| **Capacitor 220 µF 16 V** (Ø 6,3, MEDIR) | Entre o ESP e o S09 | **Presilha em C** de 6 mm, com furo para as pernas. Soldado no Vout+/Vout− do S09 |

### Pinos de trava

Pino com cabeça redonda por fora e ponta partida com um dente cônico. Empurre de fora para dentro: as duas pernas fecham, passam pelo furo Ø 3,2 e abrem atrás da parede. Para tirar, aperte as pernas por dentro com um alicate de bico.

| Pino | Aperta | Qtd no STL |
|------|--------|-----------|
| Curto | flange do XLR (2,3) + parede (3) | 3 (1 reserva) |
| Comprido | orelha da IEC (5,3) + parede (3) | 3 (1 reserva) |

Se preferir comprar pronto: **rebite plástico de pressão** (push rivet) de 3 mm também serve.

## Impressão (PETG transparente, sem suporte)

Todas as peças imprimem **sem suporte**, na posição em que estão nos STL. Conferido no modelo: nenhuma face fica com mais de 45° de balanço. O que sobra são pontes curtas e os dentes das travas (até 1,6 mm).

| | Base | Prateleira | Tampa | Pinos e linguetas |
|--|------|-----------|-------|-------------------|
| Material | **PETG transparente** | PETG transparente | PETG transparente | PETG transparente |
| Posição | Chão na mesa (como no STL) | Face de baixo na mesa (como no STL) | Face de fora na mesa, travas para cima (como no STL) | Lado chato na mesa (como no STL) |
| Camada | 0,2 mm | 0,2 mm | 0,2 mm | **0,12 mm** |
| Paredes | 4 perímetros | 3 perímetros | 4 perímetros | 100 % preenchimento |
| Preenchimento | 15 % giroide | 20 % | 15 % giroide | — |
| Suporte | **Não** | **Não** | **Não** | **Não** |

O que poderia pedir suporte, e como ficou:

| Ponto | Solução |
|-------|---------|
| Degraus da prateleira nas paredes | Já em 45° |
| Furo do XLR (Ø 19 na parede) | **Furo em gota**: o topo sobe em 45° e termina numa ponte de ~5 mm. A ponta fica escondida atrás da flange do XLR |
| Recorte da IEC | Ponte reta de 27 mm no topo. O PETG faz essa ponte com o ventilador ligado (veja abaixo) |
| Janelas das travas, janela do USB e frestas de ventilação | Pontes de 3 a 11 mm |
| Dentes das linguetas da fonte e das travas | Balanço de 0,6 a 1,6 mm, sai sem suporte |
| Túneis da lingueta do botão (tampa) | Pontes de 3 mm |
| Berços do ESP-01S e do S09, presilha do capacitor | Só paredes em pé e dentes de 0,6 mm |

Ajustes para PETG transparente:
- **Bico 235–245 °C, mesa 75–80 °C.** Em PEI lisa, passe cola bastão antes (o PETG gruda demais e pode arrancar o PEI), ou use PEI texturizada.
- **Ventilador 30–50 %**, e **100 % nas pontes**. Velocidade de ponte ~25 mm/s.
- **Velocidade de parede externa ~40 mm/s.** Mais devagar fica mais transparente e com menos fios.
- **Compensação do pé de elefante** (0,15–0,2 mm) na primeira camada. As travas da base e da prateleira encaixam por baixo.
- Fios de PETG ("stringing"): retração de 0,8–1,5 mm (direct) ou 4–6 mm (bowden) e secar o filamento (65 °C, 4 h) se estalar.
- Transparente mostra o preenchimento por dentro. Com 4 perímetros e giroide fica mais uniforme. Para ficar ainda mais limpo, use 100 % de preenchimento na tampa (ela tem só 3 mm).

## Montagem

1. Encaixe o **XLR** e a **IEC** na parede direita com a flange por fora e trave cada um com os 2 pinos.
2. Desça a **fonte** no andar de baixo, com a borneira virada para a direita, até as 4 linguetas clicarem por cima dela.
3. Ligue a **rede** (IEC → fonte: L marrom, N azul, terra verde/amarelo) pelo vão da direita, com termorretrátil em tudo. Ligue também os fios de 5 V na borneira e passe eles para cima pelo vão. Fusível de 2 A na gaveta da IEC.
4. Encaixe o **Pro Micro** na **prateleira**, fora da caixa, encaixe o **ESP-01S** e o **S09** nos berços (até as travas clicarem) e o **capacitor** na presilha, e faça as ligações deles.
5. Desça a **prateleira** até as 4 travas clicarem, com o USB do Pro Micro alinhado com a janela da esquerda.
6. Na **tampa**: aperte o **microfone** até as travas clicarem (cápsula para a grade). Coloque o **botão** no rebaixo e passe a **lingueta** pelos túneis.
7. Faça as ligações de baixa tensão do [doc 24](24-CABECA-TUBO.md). Deixe **~15 cm de folga** nos fios do mic e do botão, para abrir a tampa e virar ela de lado. Mantenha os fios da rede no vão da direita, longe dos fios de 5 V e do microfone.
8. Teste com a caixa aberta (V.ADJ da fonte em 5,0–5,1 V) e depois feche: encaixe a aba e aperte até as 5 travas clicarem.

## Ajustar

Tudo no topo de `case_cabeca_tubo.scad`. Depois rode `./export-stl.sh` (precisa do OpenSCAD 2021 ou mais novo).

| Variável | Para quê |
|----------|----------|
| `xlr_pin_dist` | Distância entre os furos do XLR. Está com **27 mm, medido pela foto**: confira antes de imprimir |
| `iec_pin_dist` | Distância entre os furos da IEC. Está com **40 mm, medido pela foto**: confira antes de imprimir |
| `iec_ear_t` | Espessura da orelha da IEC (usada no comprimento do pino comprido). Está com 5,3 mm (espessura da flange) |
| `btn_fit`, `lid_skin` | Rebaixo do botão e quanto o domo sobressai |
| `tab_bump`, `tab_t` | Força das travas da tampa (dente maior ou trava mais grossa = mais duro) |
| `folga` | Folga da fonte no comprimento (0,4 mm). Aumente se a sua impressora "engorda" as peças |
| `air_gap` | Ar entre a fonte e a prateleira (5 mm) |
| `up_h` | Altura do andar de cima (38 mm) |
| `stab_bump`, `hold_bump` | Força das travas da prateleira e das linguetas que seguram a fonte |

Para ver as peças dentro da caixa, abra o `.scad` no OpenSCAD com `PART = "montagem"` (padrão). `MOSTRAR_TAMPA = true` mostra a tampa por cima e `MOSTRAR_PRATELEIRA = false` esconde a prateleira.

> **Ainda não medido com paquímetro:** distância dos furos do XLR e da IEC, e a posição exata das pernas do botão. Se as pernas baterem na lingueta, estreite `strip_w`.
