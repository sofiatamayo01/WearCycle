//
//  ContentView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/1/26.
//

import SwiftUI
import FirebaseAuth

struct ContentView: View {
    @State private var signedIn = false
    @State private var authChecked = false
    @State private var emailVerified = false

    var body: some View {
        Group {
            if !authChecked {
                ProgressView()
            } else if !signedIn {
                LoginView()
            } else if !emailVerified {
                VerifyEmailView(emailVerified: $emailVerified)
            } else {
                MainTabView()
            }
        }
        .task {
            for await user in Auth.auth().authStateChanges {
                signedIn = (user != nil)
                emailVerified = user?.isEmailVerified ?? false
                authChecked = true
            }
        }
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.light)
}
