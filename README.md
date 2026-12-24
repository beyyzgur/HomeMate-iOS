# HomeMate

A washing machine in your pocket. HomeMate is a SwiftUI app that controls a virtual washer over **MQTT** and **Bluetooth LE**.


https://github.com/user-attachments/assets/a16ef88d-67f2-4477-9062-4065459de2aa


Pick a program, start the wash and follow it live. You can even switch from Bluetooth to Wi-Fi while it runs.

## How it works

```mermaid
flowchart LR
    App[HomeMate] <-->|Wi-Fi, MQTT| Broker[Mosquitto]
    App <-->|Bluetooth LE| Bridge[Mac bridge]
    Bridge <--> Broker
    Broker <--> Washer[Virtual washer]
```

The app never assumes a command worked. It waits for the washer to confirm, then updates the screen.

Both connections share one protocol, so the rest of the app does not care which one is in use.

## Built with

SwiftUI · MVVM · Core Bluetooth · CocoaMQTT · Swift Testing · GitHub Actions

## Run it

```bash
brew install mosquitto
brew services start mosquitto

cd simulator
npm install
node washer.mjs
```

Then open `HomeMate.xcodeproj` and run it in the simulator.

<details>
<summary>Run it on an iPhone</summary>

<br>

**Wi-Fi:** set `brokerHost` in `HomeMateApp.swift` to your Mac's local name. Add these lines to `mosquitto.conf` and restart Mosquitto:

```text
listener 1883
allow_anonymous true
```

This opens the broker without a password, so use it only on a network you trust.

**Bluetooth:** keep Mosquitto and the washer running, then start the bridge on your Mac:

```bash
cd simulator/BLEBridge
swift run
```

Choose Bluetooth from the menu in the app. It does not work in the simulator.

</details>

## Next

TCP sockets, a secured MQTT connection and a real device such as an ESP32.
