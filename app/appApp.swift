//
//  appApp.swift
//  LeanLife
//

import SwiftUI

@main
struct appApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appState)
                .task {
                    await appState.bootstrap()
                }
        }
    }
}
