//
//  WasherStyle.swift
//  HomeMate
//
//  Created by beyyzgur on 24.12.2026.
//

import SwiftUI

extension Color {
    static let panel = Color(red: 0.02, green: 0.36, blue: 0.59)
    static let panelText = Color(red: 0.76, green: 0.88, blue: 0.95)
    static let panelLine = Color(red: 0.18, green: 0.48, blue: 0.69)
    static let brand = Color(red: 0.00, green: 0.54, blue: 0.81)
    static let button = Color(red: 0.00, green: 0.47, blue: 0.72)
    static let knob = Color(red: 0.95, green: 0.97, blue: 0.99)
    static let knobRidge = Color(red: 0.73, green: 0.83, blue: 0.89)
}

extension WasherProgram {
    var title: String {
        switch self {
        case .cotton: "Pamuklu"
        case .eco: "Eko"
        case .synthetic: "Sentetik"
        case .bedding: "Nevresim"
        case .dark: "Koyu renk"
        case .wool: "Yünlü"
        case .quick: "Hızlı"
        case .spin: "Sıkma"
        }
    }

    var detail: String {
        switch self {
        case .cotton: "Tişört, havlu, iç çamaşırı"
        case .eco: "En az su ve elektrik"
        case .synthetic: "Spor kıyafet, polyester"
        case .bedding: "Çarşaf, yorgan kılıfı"
        case .dark: "Kot, siyah ve lacivertler"
        case .wool: "Kazak, atkı, bere"
        case .quick: "Az kirli çamaşır"
        case .spin: "Yalnızca suyu alır"
        }
    }
}

extension WashExtra {
    var title: String {
        switch self {
        case .prewash: "Ön yıkama"
        case .extraRinse: "Ek durulama"
        case .easyIron: "Kolay ütü"
        }
    }
}

extension WashPhase {
    var title: String {
        switch self {
        case .washing: "Yıkama"
        case .rinsing: "Durulama"
        case .spinning: "Sıkma"
        }
    }
}

extension Transport {
    var title: String {
        switch self {
        case .wifi: "Wi-Fi"
        case .bluetooth: "Bluetooth"
        }
    }

    var icon: String {
        switch self {
        case .wifi: "wifi"
        case .bluetooth: "antenna.radiowaves.left.and.right"
        }
    }
}

extension WasherAction {
    var title: String {
        switch self {
        case .start: "Başlat"
        case .pause: "Duraklat"
        case .resume: "Devam et"
        case .stop: "Durdur"
        }
    }
}

extension Int {
    var hoursAndMinutes: String {
        Duration.seconds(self * 60).formatted(.time(pattern: .hourMinute))
    }
}
