//
//  WasherViewModel.swift
//  HomeMate
//
//  Created by beyyzgur on 24.12.2026.
//

import Foundation
import Observation

@Observable
final class WasherViewModel {
    private(set) var transport: Transport
    private(set) var connectionStatus = ConnectionStatus.disconnected
    private(set) var isWasherOnline = false
    private(set) var washer: WasherState?
    var settings = WashSettings(program: .cotton)

    @ObservationIgnored private var connection: any WasherConnection
    private let makeConnection: (Transport) -> any WasherConnection
    private let defaults: UserDefaults
    private static let transportKey = "transport"

    init(defaults: UserDefaults = .standard,
         makeConnection: @escaping (Transport) -> any WasherConnection) {
        let saved = defaults.string(forKey: Self.transportKey).flatMap(Transport.init)
        let transport = saved ?? .wifi
        self.transport = transport
        self.defaults = defaults
        self.makeConnection = makeConnection
        connection = makeConnection(transport)
        listen()
    }

    func connect() {
        connection.connect()
    }

    func switchTransport(to newTransport: Transport) {
        guard newTransport != transport else { return }
        connection.onEvent = nil
        connection.disconnect()

        transport = newTransport
        defaults.set(newTransport.rawValue, forKey: Self.transportKey)
        connectionStatus = .disconnected
        isWasherOnline = false
        washer = nil

        connection = makeConnection(newTransport)
        listen()
        connection.connect()
    }

    func canPerform(_ action: WasherAction) -> Bool {
        guard connectionStatus == .connected, isWasherOnline, let washer else { return false }
        return washer.status.allowedActions.contains(action)
    }

    func perform(_ action: WasherAction) {
        guard canPerform(action) else { return }
        if action == .start {
            guard settings.isValid else { return }
            connection.send(WasherCommand(action: .start, settings: settings))
        } else {
            connection.send(WasherCommand(action: action, settings: nil))
        }
    }

    private func listen() {
        connection.onEvent = { [weak self] event in
            self?.handle(event)
        }
    }

    private func handle(_ event: WasherEvent) {
        switch event {
        case .connection(let status):
            connectionStatus = status
            isWasherOnline = false
        case .online(let isOnline):
            isWasherOnline = isOnline
        case .state(let state):
            washer = state
        }
    }
}
