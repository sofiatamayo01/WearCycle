//
//  WearCycleApp.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/1/26.
//

import SwiftUI
import FirebaseCore

@main
struct WearCycleApp: App {
    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.light)

        }
    }
}

