//
//  DemoOfflineAppApp.swift
//  DemoOfflineApp
//
//  Created by shaik.riyaz05 on 08/06/26.
//

import SwiftUI

@main
struct DemoOfflineAppApp: App {
    @StateObject private var container = AppContainer.bootstrap()

    var body: some Scene {
        WindowGroup {
            MarketplaceView(viewModel: container.marketplaceViewModel)
        }
    }
}
