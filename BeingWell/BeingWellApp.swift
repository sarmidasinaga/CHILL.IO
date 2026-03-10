// BeingWellApp.swift
// BeingWell

import SwiftUI

@main
struct BeingWellApp: App {
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .preferredColorScheme(.light)
        }
    }
}

