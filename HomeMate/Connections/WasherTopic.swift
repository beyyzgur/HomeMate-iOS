//
//  WasherTopic.swift
//  HomeMate
//
//  Created by beyyzgur on 24.12.2026.
//

import Foundation

nonisolated enum WasherTopic {
    static let command = "home/washer-01/command"
    static let state = "home/washer-01/state"
    static let online = "home/washer-01/online"
}

nonisolated extension WasherEvent {
    init?(topic: String, payload: Data) {
        switch topic {
        case WasherTopic.state:
            guard let state = try? JSONDecoder().decode(WasherState.self,
                                                        from: payload) else { return nil }
            self = .state(state)
        case WasherTopic.online:
            guard let isOnline = try? JSONDecoder().decode(Bool.self,
                                                           from: payload) else { return nil }
            self = .online(isOnline)
        default:
            return nil
        }
    }
}
