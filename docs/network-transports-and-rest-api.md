# Matter transports and REST API

MLED has two firmware network profiles. Both profiles use Matter for device commissioning and control. In the Wi-Fi profile, provide the WLAN credentials through the Matter commissioner; MLED does not run a separate Wi-Fi setup flow. The REST API operates alongside Matter and calls the same LED driver, so either control path changes the same light.

## Select the firmware profile

Select the chip with `idf.py set-target esp32`, `esp32c3`, `esp32c6`, or `esp32s3`, then select the transport in `idf.py menuconfig` under **MLED Configuration → Matter network transport**. Choose Thread or Wi-Fi, then save and build. Thread is available on 802.15.4 targets such as ESP32-C6; the supported non-802.15.4 targets use Wi-Fi. Wi-Fi network credentials are supplied by the Matter commissioner during commissioning; there is no separate Wi-Fi provisioning UI.

The checked-in default target is ESP32-C6 with Thread. Switching the target or menuconfig choice updates the saved SDK configuration; transport selection is a normal project Kconfig choice. Configure **Optional active-low button GPIO** to match your board, or leave it disabled. Check your board's pinout before choosing an LED output; GPIO availability and pins reserved for flash/USB differ by chip and board.

## REST API (Wi-Fi profile)

Once Matter commissioning has joined the device to Wi-Fi, open `http://<device-ip>/` for the local control page. On first boot, the firmware creates a random 256-bit API key, saves it in NVS, and prints it to the USB serial console. Enter that key in the page. The key is required in the `X-API-Key` header for control and key rotation.

`POST /api/state` accepts one or more JSON fields:

```json
{"on": true, "brightness": 160, "hue": 20, "saturation": 240}
```

- `on`: boolean (or `0`/`1`)
- `brightness`: integer from 0 through 254
- `hue` and `saturation`: supply both, each integer from 0 through 254

Example:

```sh
curl -X POST http://<device-ip>/api/state \
  -H 'Content-Type: application/json' \
  -H 'X-API-Key: <key>' \
  -d '{"on":true,"brightness":180}'
```

`POST /api/keys/rotate` requires the current key and returns the replacement as `{"api_key":"..."}`. Store the returned key; the old key stops working immediately. Keys persist in NVS across reboots. The REST server listens on HTTP port 80, so use it only on a trusted LAN.

## Unit tests

The Unity tests cover RGBW mixing/gains, white-channel color-temperature conversion, and invalid driver-handle behavior without requiring LED hardware. Build the test application with the repository's ESP-IDF test project:

```sh
idf.py -T test build
```

Running the tests requires an attached supported ESP32 board:

```sh
idf.py -T test flash monitor
```
