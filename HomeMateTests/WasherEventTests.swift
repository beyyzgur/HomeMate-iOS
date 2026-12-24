//
//  WasherEventTests.swift
//  HomeMate
//
//  Created by beyyzgur on 24.12.2026.
//

import Foundation
import Testing
@testable import HomeMate

struct WasherEventTests {
    @Test func readsStateMessage() {
        let json = #"{"status":"idle","program":null,"phase":null,"temperature":20,"drumSpeed":0,"remainingMinutes":0,"totalMinutes":0}"#

        let event = WasherEvent(topic: "home/washer-01/state", payload: Data(json.utf8))

        #expect(event == .state(WasherState()))
    }

    @Test func readsOnlineMessage() {
        #expect(WasherEvent(topic: "home/washer-01/online", payload: Data("true".utf8)) == .online(true))
        #expect(WasherEvent(topic: "home/washer-01/online", payload: Data("false".utf8)) == .online(false))
    }

    @Test(arguments: ["", "{bozuk", #"{"status":"flying"}"#])
    func ignoresBrokenState(text: String) {
        #expect(WasherEvent(topic: "home/washer-01/state", payload: Data(text.utf8)) == nil)
    }

    @Test func ignoresUnknownTopic() {
        #expect(WasherEvent(topic: "home/fridge-01/state", payload: Data("true".utf8)) == nil)
    }
}
