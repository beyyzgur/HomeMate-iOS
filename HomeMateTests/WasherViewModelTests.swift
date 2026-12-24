//
//  WasherViewModelTests.swift
//  HomeMate
//
//  Created by beyyzgur on 24.12.2026.
//

import Testing
@testable import HomeMate

@MainActor
final class SpyConnection: WasherConnection {
    var onEvent: ((WasherEvent) -> Void)?
    var sentCommands: [WasherCommand] = []

    func connect() {}
    func disconnect() {}
    func send(_ command: WasherCommand) { sentCommands.append(command) }
}

@MainActor
struct WasherViewModelTests {
    let connection = SpyConnection()
    let viewModel: WasherViewModel

    let idle = WasherState()
    let running = WasherState(status: .running, program: .quick, phase: .washing, remainingMinutes: 10, totalMinutes: 28)

    init() {
        viewModel = WasherViewModel(connection: connection)
    }

    private func goOnline(with state: WasherState) {
        connection.onEvent?(.connection(.connected))
        connection.onEvent?(.online(true))
        connection.onEvent?(.state(state))
    }

    @Test func showsStateSentByWasher() {
        goOnline(with: running)

        #expect(viewModel.washer == running)
    }

    @Test func startSendsSettings() {
        goOnline(with: idle)
        viewModel.settings.program = .wool
        viewModel.settings.spinSpeed = 800
        viewModel.settings.extras = [.extraRinse]

        viewModel.perform(.start)

        #expect(connection.sentCommands.count == 1)
        #expect(connection.sentCommands.first?.action == .start)
        #expect(connection.sentCommands.first?.settings == viewModel.settings)
    }

    @Test func doesNotStartWithInvalidSettings() {
        goOnline(with: idle)
        viewModel.settings.program = .wool
        viewModel.settings.temperature = 90

        viewModel.perform(.start)

        #expect(connection.sentCommands.isEmpty)
    }

    @Test func waitsForWasherInsteadOfChangingStateItself() {
        goOnline(with: idle)

        viewModel.perform(.start)

        #expect(viewModel.washer == idle)
    }

    @Test func ignoresActionThatIsNotAllowed() {
        goOnline(with: idle)

        viewModel.perform(.pause)

        #expect(connection.sentCommands.isEmpty)
    }

    @Test func blocksActionsWhenWasherIsOffline() {
        goOnline(with: running)

        connection.onEvent?(.online(false))

        #expect(!viewModel.canPerform(.pause))
    }

    @Test func blocksActionsWhenConnectionIsLost() {
        goOnline(with: running)

        connection.onEvent?(.connection(.disconnected))

        #expect(!viewModel.canPerform(.pause))
    }
    
    @Test func waitsForFreshOnlineMessageAfterReconnect() {
        goOnline(with: running)

        connection.onEvent?(.connection(.disconnected))
        connection.onEvent?(.connection(.connected))

        #expect(!viewModel.isWasherOnline)
    }
}
