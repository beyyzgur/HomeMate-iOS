//
//  WasherService.swift
//  HomeMate
//
//  Created by beyyzgur on 24.12.2026.
//

import Foundation
import CoreBluetooth

nonisolated enum WasherService {
    static let id = CBUUID(string: "8E0F1A00-5C3B-4D7E-9A61-2F4B7C9D1E00")
    static let command = CBUUID(string: "8E0F1A01-5C3B-4D7E-9A61-2F4B7C9D1E00")
    static let state = CBUUID(string: "8E0F1A02-5C3B-4D7E-9A61-2F4B7C9D1E00")
    static let online = CBUUID(string: "8E0F1A03-5C3B-4D7E-9A61-2F4B7C9D1E00")
}

nonisolated extension WasherEvent {
    init?(characteristic: CBUUID,
          value: Data) {
        switch characteristic {
        case WasherService.state:
            self.init(topic: WasherTopic.state,
                      payload: value)
        case WasherService.online:
            self.init(topic: WasherTopic.online,
                      payload: value)
        default:
            return nil
        }
    }
}
