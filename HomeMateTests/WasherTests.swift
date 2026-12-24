//
//  WasherTests.swift
//  HomeMateTests
//
//  Created by beyyzgur on 24.12.2026.
//

import Foundation
import Testing
@testable import HomeMate

struct WasherTests {
    
    @Test func decodesRunningState() throws {
        let json = #"{"status":"running","program":"quick","phase":"washing","temperature":28,"drumSpeed":50,"remainingMinutes":12,"totalMinutes":28}"#
        
        let state = try JSONDecoder().decode(WasherState.self, from: Data(json.utf8))
        
        #expect(state.status == .running)
        #expect(state.program == .quick)
        #expect(state.phase == .washing)
        #expect(state.temperature == 28)
        #expect(state.drumSpeed == 50)
        #expect(state.remainingMinutes == 12)
    }
    
    @Test func decodesIdleStateWithoutProgram() throws {
        let json = #"{"status":"idle","program":null,"phase":null,"temperature":20,"drumSpeed":0,"remainingMinutes":0,"totalMinutes":0}"#
        
        let state = try JSONDecoder().decode(WasherState.self, from: Data(json.utf8))
        
        #expect(state.status == .idle)
        #expect(state.program == nil)
    }
    
    @Test func rejectsUnknownStatus() {
        let json = #"{"status":"flying","program":null,"phase":null,"temperature":20,"drumSpeed":0,"remainingMinutes":0,"totalMinutes":0}"#
        
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(WasherState.self, from: Data(json.utf8))
        }
    }
    
    @Test(arguments: [
        (WasherStatus.idle, [WasherAction.start]),
        (.running, [.pause, .stop]),
        (.paused, [.resume, .stop]),
        (.finished, [.start]),
    ])
    func allowsOnlyValidActions(status: WasherStatus, expected: [WasherAction]) {
        #expect(status.allowedActions == expected)
    }
    
}
