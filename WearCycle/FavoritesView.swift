//
//  FavoritesView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct FavoritesView: View {
    @FirestoreQuery(collectionPath: CollectionName.listings.rawValue) private var listings: [Listing]
    @FirestoreQuery(collectionPath: CollectionName.favorites.rawValue, predicates: [.isEqualTo("ownerUID", Auth.auth().currentUser?.uid ?? "")]) private var favorites: [Favorite]

    var favoriteListings: [Listing] {
        return listings.filter { listing in
            favorites.contains { $0.listingID == listing.id }
        }
    }

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 160))], spacing: 20) {
                ForEach(favoriteListings) { listing in
                    NavigationLink {
                        ListingDetailView(listing: listing)
                    } label: {
                        ListingCardView(listing: listing)
                    }
                }
            }
            .padding()
        }
        .font(FontName.baskerville.size(15, relativeTo: .subheadline))
        .background(Color(.paper))
        .navigationTitle("Favorites")
        .overlay {
            if favoriteListings.isEmpty {
                Text("No favorites yet. Tap the heart on any listing to save it here.")
                    .foregroundStyle(Color(.muted))
                    .multilineTextAlignment(.center)
                    .padding()
            }
        }
    }
}

#Preview {
    NavigationStack {
        FavoritesView()
    }
}
