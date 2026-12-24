//
//  FakeConnection.swift
//  HomeMate
//
//  Created by beyyzgur on 24.12.2026.
//

import Foundation

/// Ağ olmadan çalışan sahte makine. Ekranı geliştirirken ve Preview'da kullanılır.
final class FakeConnection: WasherConnection {
    var onEvent: ((WasherEvent) -> Void)?

    private var state = WasherState() {
        didSet { onEvent?(.state(state)) }
    }
    private var countdown: Task<Void, Never>?

    func connect() {
        onEvent?(.connection(.connected))
        onEvent?(.online(true))
        onEvent?(.state(state))
    }

    func disconnect() {
        countdown?.cancel()
        onEvent?(.connection(.disconnected))
    }

    func send(_ command: WasherCommand) {
        countdown?.cancel()
        switch command.action {
        case .start:
            guard let settings = command.settings else { return }
            state = WasherState(
                status: .running,
                program: settings.program,
                phase: settings.program == .spin ? .spinning : .washing,
                drumSpeed: 50,
                remainingMinutes: settings.minutes,
                totalMinutes: settings.minutes
            )
            startCountdown()
        case .pause:
            state.status = .paused
        case .resume:
            state.status = .running
            startCountdown()
        case .stop:
            state = WasherState()
        }
    }

    private func startCountdown() {
        countdown = Task { [weak self] in
            while true {
                try? await Task.sleep(for: .seconds(1))
                guard let self, !Task.isCancelled, self.state.status == .running else { return }
                self.tick()
            }
        }
    }

    /// Bir saniyede toplam sürenin yaklaşık 1/45'i geçer.
    private func tick() {
        var next = state
        next.remainingMinutes = max(0, state.remainingMinutes - (state.totalMinutes + 44) / 45)
        if next.remainingMinutes == 0 {
            next.status = .finished
            next.drumSpeed = 0
        }
        state = next
    }
}
