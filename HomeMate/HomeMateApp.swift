//
//  HomeMateApp.swift
//  HomeMate
//
//  Created by beyyzgur on 23.12.2026.
//

import SwiftUI

// Simülatör Mac'in ağını kullanır; telefonda "localhost" telefonun kendisidir.
#if targetEnvironment(simulator)
private let brokerHost = "localhost"
#else
private let brokerHost = "Beyzas-MacBook-Air.local"
#endif

@main
struct HomeMateApp: App {
    @State private var viewModel = WasherViewModel(connection: MQTTConnection(host: brokerHost))
    
    var body: some Scene {
        WindowGroup {
            WasherView(viewModel: viewModel)
        }
    }
}
