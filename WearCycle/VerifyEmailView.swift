//
//  VerifyEmailView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI
import FirebaseAuth

struct VerifyEmailView: View {
    @Binding var emailVerified: Bool
    @State private var alertIsPresented = false
    @State private var alertMessage = ""

    var body: some View {
        VStack(spacing: 20) {
            LogoView()

            Image(systemName: "envelope.badge")
                .font(.largeTitle)
                .foregroundStyle(Color(.maroon))

            Text("Check your BC email")
                .font(FontName.baskervilleBold.size(22, relativeTo: .title2))

            Text("We sent a link to \(Auth.auth().currentUser?.email ?? "your @bc.edu address"). Tap the link, then come back and tap Continue. Check your Junk folder too.")
                .foregroundStyle(Color(.muted))
                .multilineTextAlignment(.center)

            Button("I've verified, continue") {
                checkVerification()
            }
            .buttonStyle(.glassProminent)
            .tint(Color(.maroon))

            Button("Send the email again") {
                resendEmail()
            }
            .tint(Color(.maroon))

            Button("Sign out") {
                signOut()
            }
            .tint(Color(.muted))
        }
        .font(FontName.baskerville.size(17))
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.paper).ignoresSafeArea())
        .alert(alertMessage, isPresented: $alertIsPresented) {
            Button("OK") { }
        }
    }

    func checkVerification() {
        guard let user = Auth.auth().currentUser else {
            print("😡 ERROR: There is no signed-in user to check.")
            return
        }
        Task {
            do {
                try await user.reload()
                guard Auth.auth().currentUser?.isEmailVerified == true else {
                    alertMessage = "Not verified yet. Tap the link in your BC email first."
                    alertIsPresented = true
                    return
                }
                let _ = try await user.getIDTokenResult(forcingRefresh: true)
                emailVerified = true
            } catch {
                print("😡 ERROR: Could not check verification for \(user.email ?? "unknown email"). \(error.localizedDescription)")
                alertMessage = error.localizedDescription
                alertIsPresented = true
            }
        }
    }

    func resendEmail() {
        guard let user = Auth.auth().currentUser else {
            print("😡 ERROR: There is no signed-in user to send an email to.")
            return
        }
        Task {
            do {
                try await user.sendEmailVerification()
                alertMessage = "Sent. Check your BC email."
                alertIsPresented = true
            } catch {
                print("😡 ERROR: Could not resend verification to \(user.email ?? "unknown email"). \(error.localizedDescription)")
                alertMessage = error.localizedDescription
                alertIsPresented = true
            }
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
    VerifyEmailView(emailVerified: .constant(false))
}
