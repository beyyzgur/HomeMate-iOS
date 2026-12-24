//
//  WasherConnection.swift
//  HomeMate
//
//  Created by beyyzgur on 24.12.2026.
//

import Foundation

nonisolated enum ConnectionStatus {
    case connecting, connected, disconnected
    case bluetoothOff, bluetoothDenied, bluetoothUnsupported
}

nonisolated enum WasherEvent: Equatable {
    case connection(ConnectionStatus)
    case online(Bool)
    case state(WasherState)
}

nonisolated struct WasherCommand: Encodable {
    let id = UUID().uuidString
    let action: WasherAction
    let settings: WashSettings?
}

protocol WasherConnection: AnyObject {
    var onEvent: ((WasherEvent) -> Void)? { get set }

    func connect()
    func disconnect()
    func send(_ command: WasherCommand)
}
