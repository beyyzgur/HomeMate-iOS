//
//  WasherServiceTests.swift
//  HomeMate
//
//  Created by beyyzgur on 24.12.2026.
//

import CoreBluetooth
import Foundation
import Testing
@testable import HomeMate

struct WasherServiceTests {
    @Test func readsOnline() {
        #expect(WasherEvent(characteristic: WasherService.online,
                            value: Data("true".utf8)) == .online(true))
    }

    @Test func readsState() {
        let json = #"{"status":"idle","program":null,"phase":null,"temperature":20,"drumSpeed":0,"remainingMinutes":0,"totalMinutes":0}"#

        #expect(WasherEvent(characteristic: WasherService.state,
                            value: Data(json.utf8)) == .state(WasherState()))
    }
}
