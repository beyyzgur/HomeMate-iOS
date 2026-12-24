//
//  WashSettingsTests.swift
//  HomeMateTests
//
//  Created by beyyzgur on 24.12.2026.
//

import Foundation
import Testing
@testable import HomeMate

struct WashSettingsTests {
    @Test(arguments: WasherProgram.allCases)
    func defaultsAreValid(program: WasherProgram) {
        #expect(WashSettings(program: program).isValid)
    }

    @Test func changingProgramLoadsItsDefaults() {
        var settings = WashSettings(program: .cotton)
        settings.temperature = 90

        settings.program = .wool

        #expect(settings.temperature == 30)
        #expect(settings.spinSpeed == 600)
    }

    @Test func woolRejectsHotWaterAndFastSpin() {
        var settings = WashSettings(program: .wool)

        settings.temperature = 60
        #expect(!settings.isValid)

        settings.temperature = 40
        settings.spinSpeed = 1200
        #expect(!settings.isValid)
    }

    @Test func extrasAndHeatAddTime() {
        var settings = WashSettings(program: .cotton)
        #expect(settings.minutes == 155)

        settings.extras = [.prewash, .extraRinse]
        #expect(settings.minutes == 185)

        settings.temperature = 60
        #expect(settings.minutes == 200)
    }

    @Test func encodesForWasher() throws {
        var settings = WashSettings(program: .eco)
        settings.extras = [.easyIron]

        let data = try JSONEncoder().encode(settings)
        let json = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])

        #expect(json["program"] as? String == "eco")
        #expect(json["temperature"] as? Int == 40)
        #expect(json["spinSpeed"] as? Int == 1400)
        #expect(json["extras"] as? [String] == ["easyIron"])
    }
}
