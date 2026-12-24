//
//  MQTTConnection.swift
//  HomeMate
//
//  Created by beyyzgur on 24.12.2026.
//

import CocoaMQTT
import Foundation

final class MQTTConnection: WasherConnection {
    var onEvent: ((WasherEvent) -> Void)?

    private let mqtt: CocoaMQTT

    init(host: String = "localhost",
         port: UInt16 = 1883) {
        let clientID = "homemate-\(UUID().uuidString.prefix(8))"
        mqtt = CocoaMQTT(clientID: clientID,
                         host: host,
                         port: port)
        mqtt.autoReconnect = true
        mqtt.maxAutoReconnectTimeInterval = 8

        mqtt.didChangeState = { [weak self] _, state in
            self?.onEvent?(.connection(ConnectionStatus(state)))
        }
        mqtt.didConnectAck = { mqtt, ack in
            guard ack == .accept else { return }
            mqtt.subscribe([(WasherTopic.state, .qos1),
                            (WasherTopic.online, .qos1)])
        }
        mqtt.didReceiveMessage = { [weak self] _, message, _ in
            guard let event = WasherEvent(topic: message.topic,
                                          payload: Data(message.payload)) else { return }
            self?.onEvent?(event)
        }
    }

    func connect() {
        guard mqtt.connState == .disconnected else { return }
        _ = mqtt.connect()
    }

    func disconnect() {
        mqtt.disconnect()
    }

    func send(_ command: WasherCommand) {
        guard let data = try? JSONEncoder().encode(command) else { return }
        mqtt.publish(CocoaMQTTMessage(topic: WasherTopic.command,
                                      payload: [UInt8](data),
                                      qos: .qos1,
                                      retained: false))
    }
}

private extension ConnectionStatus {
    init(_ state: CocoaMQTTConnState) {
        switch state {
        case .connecting: self = .connecting
        case .connected: self = .connected
        case .disconnected: self = .disconnected
        }
    }
}
