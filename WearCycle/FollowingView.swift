//
//  FollowingView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct FollowingView: View {
    @FirestoreQuery(collectionPath: CollectionName.listings.rawValue) private var listings: [Listing]
    @FirestoreQuery(collectionPath: CollectionName.follows.rawValue, predicates: [.isEqualTo("ownerUID", Auth.auth().currentUser?.uid ?? "")]) private var follows: [Follow]

    var followedListings: [Listing] {
        let results = listings.filter { listing in
            !listing.isSold && follows.contains { $0.sellerUID == listing.ownerUID }
        }
        return results.sorted { $0.createdAt > $1.createdAt }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        ForEach(follows) { follow in
                            ChipView(title: follow.sellerName, isSelected: false)
                        }
                    }
                    .padding(.horizontal)
                }

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 160))], spacing: 20) {
                    ForEach(followedListings) { listing in
                        NavigationLink {
                            ListingDetailView(listing: listing)
                        } label: {
                            ListingCardView(listing: listing)
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .font(FontName.baskerville.size(15, relativeTo: .subheadline))
        .background(Color(.paper))
        .navigationTitle("Following")
        .overlay {
            if follows.isEmpty {
                Text("You're not following anyone yet. Tap Follow next to a seller's name on any listing.")
                    .foregroundStyle(Color(.muted))
                    .multilineTextAlignment(.center)
                    .padding()
            }
        }
    }
}

#Preview {
    NavigationStack {
        FollowingView()
    }
}
