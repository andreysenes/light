# Cabeça do tubo — ESP-01

> **Não usado desde dez/2026:** a cabeça do tubo passou para uma placa só. Veja [firmware/cabeca-tubo-esp32/](../cabeca-tubo-esp32/).

Wi-Fi + página web que controla o tubo. Repassa os comandos ao Pro Micro pela UART (protocolo em [docs/24-CABECA-TUBO.md](../../docs/24-CABECA-TUBO.md#protocolo-pro-micro--esp-01)).

| Item | Valor |
|------|-------|
| Placa na IDE | Generic ESP8266 Module, Flash 1MB (FS: none) |
| Pacote de placas | `https://arduino.esp8266.com/stable/package_esp8266com_index.json` |
| Bibliotecas | Só as do pacote esp8266 |
| Alimentação | **3,3 V** do módulo S09 (nunca ligar direto no 5 V) |

## Primeiro uso

1. Sem rede salva, cria o Wi-Fi **Light-Tubo** (senha `luz12345`) → abrir **http://192.168.4.1**.
2. Na seção **Wi-Fi** da página, salvar a rede de casa. Depois: **http://light.local** ou o IP do roteador.
3. Se a rede de casa não conectar em 15 s, volta ao **Light-Tubo**.

Não use `Serial.print` para debug: a Serial é o fio que vai ao Pro Micro.

## Um fio só (`ESP_ONE_WAY 1`, padrão)

Só o **TX do ESP** vai ao **RX (D0)** do Pro Micro; o RX do ESP fica solto. Cada comando sai com sequência e checksum, repetido 6 vezes. A página não mostra o nível do microfone nem o que foi mudado pelo botão. Com o fio de volta (e divisor), use `ESP_ONE_WAY 0` aqui e no Pro Micro.
