import CocoaMQTT
import CoreBluetooth
import Foundation

/// Mac'i Bluetooth'lu bir çamaşır makinesi gibi gösterir.
/// Bluetooth'tan gelen komutu MQTT'ye, MQTT'den gelen durumu Bluetooth'a taşır.
final class Bridge: NSObject {
    private static let serviceID = CBUUID(string: "8E0F1A00-5C3B-4D7E-9A61-2F4B7C9D1E00")
    private static let topic = "home/washer-01"

    private let command = CBMutableCharacteristic(
        type: CBUUID(string: "8E0F1A01-5C3B-4D7E-9A61-2F4B7C9D1E00"),
        properties: .write, value: nil, permissions: .writeable
    )
    private let state = CBMutableCharacteristic(
        type: CBUUID(string: "8E0F1A02-5C3B-4D7E-9A61-2F4B7C9D1E00"),
        properties: [.read, .notify], value: nil, permissions: .readable
    )
    private let online = CBMutableCharacteristic(
        type: CBUUID(string: "8E0F1A03-5C3B-4D7E-9A61-2F4B7C9D1E00"),
        properties: [.read, .notify], value: nil, permissions: .readable
    )
    /// Telefona gösterilecek son değerler
    private var values: [CBUUID: Data] = [:]

    private let mqtt = CocoaMQTT(clientID: "ble-bridge-\(UUID().uuidString.prefix(8))",
                                 host: "localhost", port: 1883)
    private var peripheral: CBPeripheralManager?

    func start() {
        mqtt.autoReconnect = true
        mqtt.maxAutoReconnectTimeInterval = 8
        mqtt.didConnectAck = { mqtt, ack in
            guard ack == .accept else { return }
            print("Broker'a bağlandı")
            mqtt.subscribe([("\(Self.topic)/state", .qos1), ("\(Self.topic)/online", .qos1)])
        }
        mqtt.didChangeState = { [weak self] _, status in
            guard let self, status == .disconnected else { return }
            self.update(self.online, with: Data("false".utf8))
        }
        mqtt.didReceiveMessage = { [weak self] _, message, _ in
            guard let self else { return }
            let isState = message.topic == "\(Self.topic)/state"
            self.update(isState ? self.state : self.online, with: Data(message.payload))
        }
        _ = mqtt.connect()
        peripheral = CBPeripheralManager(delegate: self, queue: nil)
    }

    private func update(_ characteristic: CBMutableCharacteristic, with value: Data) {
        values[characteristic.uuid] = value
        peripheral?.updateValue(value, for: characteristic, onSubscribedCentrals: nil)
    }
}

extension Bridge: CBPeripheralManagerDelegate {
    func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
        guard peripheral.state == .poweredOn else {
            print("Bluetooth kullanılamıyor (kapalı ya da izin yok)")
            return
        }
        let service = CBMutableService(type: Self.serviceID, primary: true)
        service.characteristics = [command, state, online]
        peripheral.removeAllServices()
        peripheral.add(service)
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, didAdd service: CBService, error: Error?) {
        if let error { return print("Servis eklenemedi:", error.localizedDescription) }
        peripheral.startAdvertising([
            CBAdvertisementDataLocalNameKey: "HomeMate",
            CBAdvertisementDataServiceUUIDsKey: [Self.serviceID],
        ])
    }

    func peripheralManagerDidStartAdvertising(_ peripheral: CBPeripheralManager, error: Error?) {
        print(error.map { "Yayın başlamadı: \($0.localizedDescription)" } ?? "Bluetooth yayını başladı")
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, central: CBCentral,
                           didSubscribeTo characteristic: CBCharacteristic) {
        print("Telefon dinliyor, bir bildirim en fazla", central.maximumUpdateValueLength, "bayt")
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, didReceiveRead request: CBATTRequest) {
        let value = values[request.characteristic.uuid] ?? Data()
        guard request.offset <= value.count else {
            return peripheral.respond(to: request, withResult: .invalidOffset)
        }
        request.value = value.subdata(in: request.offset..<value.count)
        peripheral.respond(to: request, withResult: .success)
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, didReceiveWrite requests: [CBATTRequest]) {
        guard let first = requests.first else { return }
        guard mqtt.connState == .connected else {
            return peripheral.respond(to: first, withResult: .unlikelyError)
        }
        // Uzun bir komut birkaç parça halinde gelebilir
        let data = requests.sorted { $0.offset < $1.offset }.reduce(Data()) { $0 + ($1.value ?? Data()) }
        mqtt.publish(CocoaMQTTMessage(topic: "\(Self.topic)/command", payload: [UInt8](data), qos: .qos1))
        print("Komut geldi:", String(decoding: data, as: UTF8.self))
        peripheral.respond(to: first, withResult: .success)
    }

    /// Bildirim kuyruğu dolduysa, boşalınca son değerleri yeniden yollar
    func peripheralManagerIsReady(toUpdateSubscribers peripheral: CBPeripheralManager) {
        for characteristic in [state, online] {
            guard let value = values[characteristic.uuid] else { continue }
            peripheral.updateValue(value, for: characteristic, onSubscribedCentrals: nil)
        }
    }
}
