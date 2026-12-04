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
            List {
                Text("Signed in as \(Auth.auth().currentUser?.email ?? "unknown email")")
                    .foregroundStyle(Color(.muted))

                NavigationLink {
                    EditProfileView()
                } label: {
                    HStack {
                        Image(systemName: "person.crop.circle")
                            .foregroundStyle(Color(.maroon))
                        Text("Edit profile")
                    }
                }

                NavigationLink {
                    FavoritesView()
                } label: {
                    HStack {
                        Image(systemName: "heart")
                            .foregroundStyle(Color(.maroon))
                        Text("Favorites")
                    }
                }

                NavigationLink {
                    FollowingView()
                } label: {
                    HStack {
                        Image(systemName: "person.2")
                            .foregroundStyle(Color(.maroon))
                        Text("Following")
                    }
                }

                NavigationLink {
                    SupportView()
                } label: {
                    HStack {
                        Image(systemName: "questionmark.circle")
                            .foregroundStyle(Color(.maroon))
                        Text("Support")
                    }
                }

                if let websiteURL = URL(string: SupportPage.websiteAddress) {
                    Link(destination: websiteURL) {
                        HStack {
                            Image(systemName: "globe")
                                .foregroundStyle(Color(.maroon))
                            Text("Visit WearCycle.com")
                                .foregroundStyle(Color(.ink))
                        }
                    }
                }
            }
            .listStyle(.plain)
            .font(FontName.baskerville.size(17))
            .navigationTitle("Profile")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Sign out", systemImage: "rectangle.portrait.and.arrow.right") {
                        signOut()
                    }
                }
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
    ProfileView()
}
