//
//  MainTabView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("Home", systemImage: "house") {
                HomeView()
            }
            Tab("Sell", systemImage: "plus.square") {
                ClosetView()
            }
            Tab("Profile", systemImage: "person") {
                ProfileView()
            }
        }
        .tint(Color(.maroon))
    }
}

#Preview {
    MainTabView()
}
