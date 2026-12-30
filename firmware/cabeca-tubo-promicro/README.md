# Cabeça do tubo — Pro Micro

> **Não usado desde dez/2026:** a cabeça do tubo passou para uma placa só. Veja [firmware/cabeca-tubo-esp32/](../cabeca-tubo-esp32/).

Controla sozinho o tubo WS2812B de 4 m (200 LEDs) pela saída XLR. Recebe comandos do ESP-01 (página web), do botão e do USB; lê o microfone para VU e batida.

Guia completo (ligações, alimentação, protocolo): [docs/24-CABECA-TUBO.md](../../docs/24-CABECA-TUBO.md)

| Item | Valor |
|------|-------|
| Placa na IDE | Arduino Leonardo / SparkFun Pro Micro 5V 16MHz |
| Biblioteca | FastLED |
| DATA do tubo | D5 → XLR pino 3 |
| ESP-01 | Só o TX do ESP → RX (D0), 115200 (`ESP_ONE_WAY 1`) |
| Microfone | A0 |
| Botão | D7 → GND |

## Ajustes no topo do `.ino`

| Define | Padrão | Quando mudar |
|--------|--------|--------------|
| `POWER_FROM_SUPPLY` | `1` (fonte 5 V 10 A, limite 4 A) | `0` para testar só no USB (350 mA) |
| `TUBE_END_INJECTION` | `0` | `1` se levar 5 V/GND da fonte também à ponta final do tubo (limite 8 A) |
| `LED_TYPE` | `WS2812B` | `WS2811` se for o tubo D15 antigo |
| `COLOR_ORDER` | `GRB` | Se vermelho e verde aparecerem trocados |
| `NUM_LEDS` | `200` | Outro comprimento (50 por metro) |

## Teste sem ESP-01

Serial Monitor a 115200 com "Nova linha": `n` (próximo padrão), `m6` (VU), `b80` (brilho), `h0` (vermelho), `?` (estado).
