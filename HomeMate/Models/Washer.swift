//
//  Washer.swift
//  HomeMate
//
//  Created by beyyzgur on 24.12.2026.
//

import Foundation

nonisolated enum WasherStatus: String, Decodable {
    case idle, running, paused, finished

    var allowedActions: [WasherAction] {
        switch self {
        case .idle, .finished: [.start]
        case .running: [.pause, .stop]
        case .paused: [.resume, .stop]
        }
    }
}

nonisolated enum WasherAction: String, Encodable {
    case start, pause, resume, stop
}

nonisolated enum WashPhase: String, Decodable, CaseIterable {
    case washing, rinsing, spinning
}

nonisolated struct WasherState: Decodable, Equatable {
    var status = WasherStatus.idle
    var program: WasherProgram?
    var phase: WashPhase?
    var temperature = 20
    var drumSpeed = 0
    var remainingMinutes = 0
    var totalMinutes = 0
}
