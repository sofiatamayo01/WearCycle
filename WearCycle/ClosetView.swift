//
//  ClosetView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct ClosetView: View {
    @FirestoreQuery(collectionPath: CollectionName.listings.rawValue, predicates: [.isEqualTo("ownerUID", Auth.auth().currentUser?.uid ?? "")]) private var listings: [Listing]
    @State private var sheetIsPresented = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(listings) { listing in
                    HStack(spacing: 12) {
                        AsyncImage(url: URL(string: listing.imageURLs.first ?? "")) { image in
                            image
                                .resizable()
                                .scaledToFit()
                        } placeholder: {
                            ProgressView()
                        }
                        .frame(width: 60, height: 75)
                        .clipShape(.rect(cornerRadius: 8))

                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                if listing.canBuy {
                                    Text("BUY")
                                }
                                if listing.canRent {
                                    Text("RENT")
                                }
                            }
                            .font(.caption)
                            .bold()
                            .foregroundStyle(Color(.maroon))

                            Text(listing.title)
                                .lineLimit(1)
                                .foregroundStyle(Color(.ink))

                            if listing.canBuy {
                                Text(listing.price.formatted(.currency(code: "USD")))
                                    .foregroundStyle(Color(.muted))
                            }
                            if listing.canRent {
                                Text("\(listing.rentPrice.formatted(.currency(code: "USD"))) for \(listing.rentDays) days")
                                    .foregroundStyle(Color(.muted))
                            }
                        }
                    }
                }
            }
            .listStyle(.plain)
            .font(FontName.baskerville.size(15, relativeTo: .subheadline))
            .navigationTitle("Your Closet")
            .overlay {
                if listings.isEmpty {
                    Text("Nothing listed yet. Tap + to sell or rent something.")
                        .foregroundStyle(Color(.muted))
                        .multilineTextAlignment(.center)
                        .padding()
                }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add", systemImage: "plus") {
                        sheetIsPresented = true
                    }
                }
            }
            .sheet(isPresented: $sheetIsPresented) {
                NavigationStack {
                    ListingEditView(listing: Listing())
                }
                .interactiveDismissDisabled()
            }
        }
    }
}

#Preview {
    ClosetView()
}
