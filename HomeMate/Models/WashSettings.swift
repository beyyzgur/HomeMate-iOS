//
//  WashSettings.swift
//  HomeMate
//
//  Created by beyyzgur on 24.12.2026.
//

import Foundation

nonisolated enum WasherProgram: String,
                                Codable,
                                CaseIterable {
    case cotton, eco, synthetic, bedding, dark, wool, quick, spin

    var baseMinutes: Int {
        switch self {
        case .cotton: 155
        case .eco: 210
        case .synthetic: 120
        case .bedding: 140
        case .dark: 100
        case .wool: 45
        case .quick: 28
        case .spin: 15
        }
    }

    var defaultTemperature: Int {
        switch self {
        case .cotton, .eco, .synthetic: 40
        case .bedding: 60
        case .dark, .wool, .quick: 30
        case .spin: 0
        }
    }

    var maxTemperature: Int {
        switch self {
        case .cotton, .bedding: 90
        case .eco, .synthetic: 60
        case .dark, .wool, .quick: 40
        case .spin: 0
        }
    }

    var defaultSpinSpeed: Int {
        switch self {
        case .eco: 1400
        case .cotton, .quick, .spin: 1200
        case .synthetic, .bedding, .dark: 1000
        case .wool: 600
        }
    }

    var maxSpinSpeed: Int {
        switch self {
        case .cotton, .eco, .quick, .spin: 1400
        case .synthetic, .bedding, .dark: 1200
        case .wool: 800
        }
    }
}

nonisolated enum WashExtra: String,
                            Encodable,
                            CaseIterable {
    case prewash, extraRinse, easyIron
}

nonisolated struct WashSettings: Encodable,
                                 Equatable {
    static let temperatures = [0, 20, 30, 40, 60, 90]
    static let spinSpeeds = [0, 600, 800, 1000, 1200, 1400]

    var program: WasherProgram {
        didSet {
            temperature = program.defaultTemperature
            spinSpeed = program.defaultSpinSpeed
        }
    }
    var temperature: Int
    var spinSpeed: Int
    var extras: Set<WashExtra> = []

    init(program: WasherProgram) {
        self.program = program
        temperature = program.defaultTemperature
        spinSpeed = program.defaultSpinSpeed
    }

    var isValid: Bool {
        Self.temperatures.contains(temperature) && temperature <= program.maxTemperature
            && Self.spinSpeeds.contains(spinSpeed) && spinSpeed <= program.maxSpinSpeed
    }

    var minutes: Int {
        guard program != .spin else { return program.baseMinutes }
        var minutes = program.baseMinutes
        if temperature > program.defaultTemperature, temperature >= 60 { minutes += 15 }
        if extras.contains(.prewash) { minutes += 18 }
        if extras.contains(.extraRinse) { minutes += 12 }
        return minutes
    }
}
