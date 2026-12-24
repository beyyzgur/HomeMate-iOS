//
//  HomeMateApp.swift
//  HomeMate
//
//  Created by beyyzgur on 23.12.2026.
//

import SwiftUI

#if targetEnvironment(simulator)
private let brokerHost = "localhost"
#else
private let brokerHost = "Beyzas-MacBook-Air.local"
#endif

@main
struct HomeMateApp: App {
    @State private var viewModel = WasherViewModel { transport in
        switch transport {
        case .wifi: return MQTTConnection(host: brokerHost)
        case .bluetooth: return BLEConnection()
        }
    }
    
    var body: some Scene {
        WindowGroup {
            WasherView(viewModel: viewModel)
        }
    }
}
