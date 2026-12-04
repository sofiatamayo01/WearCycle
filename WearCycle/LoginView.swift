//
//  LoginView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct LoginView: View {
    enum Mode: String, CaseIterable {
        case createAccount = "Create account"
        case signIn = "Sign in"
    }

    @State private var mode = Mode.createAccount
    @State private var fullName = ""
    @State private var email = ""
    @State private var username = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var acceptedTerms = false
    @State private var alertIsPresented = false
    @State private var alertMessage = ""

    var isBCEmail: Bool {
        return email.lowercased().hasSuffix("@bc.edu")
    }

    var canCreateAccount: Bool {
        return !fullName.isEmpty && !username.isEmpty && isBCEmail && password.count >= 6 && password == confirmPassword && acceptedTerms
    }

    var canSignIn: Bool {
        return isBCEmail && !password.isEmpty
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                LogoView(points: 36)

                Text("A Boston College @bc.edu email is required to join WearCycle.")
                    .foregroundStyle(Color(.muted))
                    .multilineTextAlignment(.center)

                Picker("Mode", selection: $mode) {
                    ForEach(Mode.allCases, id: \.self) { mode in
                        Text(mode.rawValue)
                            .tag(mode)
                    }
                }
                .pickerStyle(.segmented)

                if mode == .createAccount {
                    TextField("Full name", text: $fullName)
                        .textFieldStyle(.roundedBorder)
                }

                TextField("name@bc.edu", text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder)

                if mode == .createAccount {
                    TextField("Username", text: $username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .textFieldStyle(.roundedBorder)
                }

                SecureField("Password (6 or more characters)", text: $password)
                    .textFieldStyle(.roundedBorder)

                if mode == .createAccount {
                    SecureField("Confirm password", text: $confirmPassword)
                        .textFieldStyle(.roundedBorder)

                    Toggle(isOn: $acceptedTerms) {
                        Text("I understand that WearCycle only connects BC students. Buyers and sellers arrange payment, meetup, and handoff themselves and are responsible for their own exchanges.")
                            .font(FontName.baskerville.size(13, relativeTo: .footnote))
                            .foregroundStyle(Color(.ink))
                    }
                    .tint(Color(.maroon))

                    Button("Create account") {
                        createAccount()
                    }
                    .buttonStyle(.glassProminent)
                    .tint(Color(.maroon))
                    .disabled(!canCreateAccount)
                } else {
                    Button("Sign in") {
                        signIn()
                    }
                    .buttonStyle(.glassProminent)
                    .tint(Color(.maroon))
                    .disabled(!canSignIn)
                }
            }
            .padding()
        }
        .font(FontName.baskerville.size(17))
        .background(Color(.paper).ignoresSafeArea())
        .alert(alertMessage, isPresented: $alertIsPresented) {
            Button("OK") { }
        }
    }

    func createAccount() {
        Task {
            do {
                let result = try await Auth.auth().createUser(withEmail: email, password: password)
                var appUser = AppUser()
                appUser.fullName = fullName
                appUser.username = username
                appUser.email = email.lowercased()
                let data = try Firestore.Encoder().encode(appUser)
                try await Firestore.firestore().collection(CollectionName.users.rawValue).document(result.user.uid).setData(data)
                try await result.user.sendEmailVerification()
            } catch {
                print("😡 ERROR: Could not create an account for \(email). \(error.localizedDescription)")
                alertMessage = error.localizedDescription
                alertIsPresented = true
            }
        }
    }

    func signIn() {
        Task {
            do {
                let _ = try await Auth.auth().signIn(withEmail: email, password: password)
            } catch {
                print("😡 ERROR: Could not sign in \(email). \(error.localizedDescription)")
                alertMessage = error.localizedDescription
                alertIsPresented = true
            }
        }
    }
}

#Preview {
    LoginView()
}
