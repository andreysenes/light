# Cabeça do tubo — ESP-01

Wi-Fi + página web que controla o tubo. Repassa os comandos ao Pro Micro pela UART (protocolo em [docs/24-CABECA-TUBO.md](../../docs/24-CABECA-TUBO.md#protocolo-pro-micro--esp-01)).

| Item | Valor |
|------|-------|
| Placa na IDE | Generic ESP8266 Module, Flash 1MB (FS: none) |
| Pacote de placas | `https://arduino.esp8266.com/stable/package_esp8266com_index.json` |
| Bibliotecas | Só as do pacote esp8266 |
| Alimentação | Encaixado no **adaptador ESP-01 5 V** (o ESP-01 sozinho é 3,3 V: nunca ligar direto no 5 V) |

## Primeiro uso

1. Sem rede salva, cria o Wi-Fi **Light-Tubo** (senha `luz12345`) → abrir **http://192.168.4.1**.
2. Na seção **Wi-Fi** da página, salvar a rede de casa. Depois: **http://light.local** ou o IP do roteador.
3. Se a rede de casa não conectar em 15 s, volta ao **Light-Tubo**.

Não use `Serial.print` para debug: a Serial é o fio que vai ao Pro Micro.
