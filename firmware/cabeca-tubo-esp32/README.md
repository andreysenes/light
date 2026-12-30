# Cabeça do tubo — ESP32-S3-Zero (placa única)

Uma placa faz tudo: padrões no tubo WS2812B de 4 m (200 LEDs), microfone MAX4466 (VU e batida), botão e página web pelo Wi-Fi. Substitui Pro Micro + ESP-01S + S09.

Guia completo (ligações, 74AHCT125, alimentação, uso): [docs/24-CABECA-TUBO.md](../../docs/24-CABECA-TUBO.md)

| Item | Valor |
|------|-------|
| Placa | Waveshare ESP32-S3-Zero |
| Arduino IDE | pacote **esp32** (Espressif) 3.x · placa **ESP32S3 Dev Module** · **USB CDC On Boot: Enabled** |
| Biblioteca | FastLED |
| DATA do tubo | GPIO4 → 74AHCT125 (1A→1Y) → XLR pino 3 |
| Microfone | GPIO1 (ADC1), mic alimentado no 3V3 |
| Botão | GPIO5 → GND |

## Ajustes no topo do `.ino`

| Define | Padrão | Quando mudar |
|--------|--------|--------------|
| `LED_PIN` / `MIC_PIN` / `BUTTON_PIN` | 4 / 1 / 5 | Outra placa ou outra fiação (mic só em GPIO1–10) |
| `POWER_FROM_SUPPLY` | `1` (fonte 5 V 10 A, limite 4 A) | `0` para testar só no USB (300 mA) |
| `TUBE_END_INJECTION` | `0` | `1` com 5 V/GND também na ponta final do tubo (limite 8 A) |
| `COLOR_ORDER` | `GRB` | Se vermelho e verde aparecerem trocados |

**Para gravar:** fonte desligada e XLR do tubo fora. O pino 5V da placa é ligado direto ao USB, sem diodo.
