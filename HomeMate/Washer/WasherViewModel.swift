//
//  WasherViewModel.swift
//  HomeMate
//
//  Created by beyyzgur on 24.12.2026.
//

import Observation

@Observable
final class WasherViewModel {
    private(set) var connectionStatus = ConnectionStatus.disconnected
    private(set) var isWasherOnline = false
    private(set) var washer: WasherState?
    var settings = WashSettings(program: .cotton)

    private let connection: any WasherConnection

    init(connection: any WasherConnection) {
        self.connection = connection
        connection.onEvent = { [weak self] event in
            self?.handle(event)
        }
    }

    func connect() {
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
