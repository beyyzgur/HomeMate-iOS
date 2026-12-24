//
//  BLEConnection.swift
//  HomeMate
//
//  Created by beyyzgur on 24.12.2026.
//

import CoreBluetooth
import Foundation

final class BLEConnection: NSObject, WasherConnection {
    var onEvent: ((WasherEvent) -> Void)?

    private var central: CBCentralManager?
    private var washer: CBPeripheral?
    private var commandCharacteristic: CBCharacteristic?

    func connect() {
        guard central == nil else { return }
        onEvent?(.connection(.connecting))
        central = CBCentralManager(delegate: self, queue: nil)
    }

    func disconnect() {
        central?.stopScan()
        if let washer { central?.cancelPeripheralConnection(washer) }
        central = nil
        forgetWasher()
        onEvent?(.connection(.disconnected))
    }

    func send(_ command: WasherCommand) {
        guard let washer, let commandCharacteristic,
              let data = try? JSONEncoder().encode(command) else { return }
        washer.writeValue(data, for: commandCharacteristic, type: .withResponse)
    }

    private func searchForWasher() {
        forgetWasher()
        onEvent?(.connection(.connecting))
        central?.scanForPeripherals(withServices: [WasherService.id])
    }

    private func forgetWasher() {
        washer = nil
        commandCharacteristic = nil
    }
}

// MARK: - Makineyi bulma ve bağlanma

extension BLEConnection: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        guard central.state != .poweredOn else { return searchForWasher() }
        forgetWasher()
        let status: ConnectionStatus = switch central.state {
        case .poweredOff: .bluetoothOff
        case .unauthorized: .bluetoothDenied
        case .unsupported: .bluetoothUnsupported
        default: .connecting
        }
        onEvent?(.connection(status))
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any], rssi: NSNumber) {
        central.stopScan()
        washer = peripheral
        peripheral.delegate = self
        central.connect(peripheral)
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        peripheral.discoverServices([WasherService.id])
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral,
                        error: Error?) {
        searchForWasher()
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral,
                        error: Error?) {
        searchForWasher()
    }
}

// MARK: - Makineyle konuşma

extension BLEConnection: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard let service = peripheral.services?.first(where: { $0.uuid == WasherService.id }) else {
            central?.cancelPeripheralConnection(peripheral)
            return
        }
        peripheral.discoverCharacteristics(
            [WasherService.command, WasherService.state, WasherService.online],
            for: service
        )
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService,
                    error: Error?) {
        let characteristics = service.characteristics ?? []
        commandCharacteristic = characteristics.first { $0.uuid == WasherService.command }
        onEvent?(.connection(.connected))

        for characteristic in characteristics where characteristic.uuid != WasherService.command {
            peripheral.setNotifyValue(true, for: characteristic)
            peripheral.readValue(for: characteristic)
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic,
                    error: Error?) {
        guard error == nil, let value = characteristic.value,
              let event = WasherEvent(characteristic: characteristic.uuid, value: value) else { return }
        onEvent?(event)
    }

    func peripheral(_ peripheral: CBPeripheral, didModifyServices invalidatedServices: [CBService]) {
        guard invalidatedServices.contains(where: { $0.uuid == WasherService.id }) else { return }
        central?.cancelPeripheralConnection(peripheral)
    }
}
