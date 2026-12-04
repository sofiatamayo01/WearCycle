//
//  ProfileView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI
import FirebaseAuth

struct ProfileView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                LogoView()

                Text("Signed in as \(Auth.auth().currentUser?.email ?? "unknown email")")
                    .foregroundStyle(Color(.ink))

                Button("Sign out", systemImage: "rectangle.portrait.and.arrow.right") {
                    signOut()
                }
                .buttonStyle(.glassProminent)
                .tint(Color(.maroon))
            }
            .font(FontName.baskerville.size(17))
            .navigationTitle("Profile")
        }
    }

    func signOut() {
        do {
            try Auth.auth().signOut()
        } catch {
            print("😡 ERROR: Could not sign out. \(error.localizedDescription)")
        }
    }
}

#Preview {
    ProfileView()
}
