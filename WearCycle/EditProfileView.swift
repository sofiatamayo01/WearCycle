//
//  EditProfileView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct EditProfileView: View {
    @State private var appUser = AppUser()
    @State private var venmo = ""
    @State private var isLoading = true
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Full name")
                .font(.caption)
                .foregroundStyle(Color(.muted))
            TextField("Full name", text: $appUser.fullName)
                .textFieldStyle(.roundedBorder)

            Text("Username")
                .font(.caption)
                .foregroundStyle(Color(.muted))
            TextField("Username", text: $appUser.username)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            Text("Venmo username")
                .font(.caption)
                .foregroundStyle(Color(.muted))
            HStack {
                Text("@")
                TextField("venmo-username", text: $venmo)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder)
            }
            Text("Buyers see your Venmo username on accepted orders so they can pay you at pickup. Leave it empty to hide it.")
                .font(.caption)
                .foregroundStyle(Color(.muted))

            Spacer()
        }
        .padding()
        .font(FontName.baskerville.size(17))
        .background(Color(.paper).ignoresSafeArea())
        .overlay {
            if isLoading {
                ProgressView()
            }
        }
        .navigationTitle("Edit profile")
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(role: .cancel) {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(role: .confirm) {
                    saveData()
                }
                .disabled(appUser.fullName.isEmpty || isLoading)
            }
        }
        .task {
            loadData()
        }
    }

    func loadData() {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("😡 ERROR: No one is signed in, so the profile could not be loaded.")
            return
        }
        Task {
            do {
                let snapshot = try await Firestore.firestore().collection(CollectionName.users.rawValue).document(uid).getDocument()
                appUser = try snapshot.data(as: AppUser.self)
                venmo = appUser.venmoHandle ?? ""
            } catch {
                print("😡 ERROR: Could not load the profile for \(uid). \(error.localizedDescription)")
            }
            isLoading = false
        }
    }

    func saveData() {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("😡 ERROR: No one is signed in, so the profile could not be saved.")
            return
        }
        var cleanVenmo = venmo
        if cleanVenmo.hasPrefix("@") {
            cleanVenmo.removeFirst()
        }
        appUser.venmoHandle = cleanVenmo.isEmpty ? nil : cleanVenmo
        Task {
            do {
                let data = try Firestore.Encoder().encode(appUser)
                try await Firestore.firestore().collection(CollectionName.users.rawValue).document(uid).setData(data)
                dismiss()
            } catch {
                print("😡 ERROR: Could not save the profile for \(appUser.fullName). \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    NavigationStack {
        EditProfileView()
    }
}
