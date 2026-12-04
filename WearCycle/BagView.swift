//
//  BagView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct BagView: View {
    enum BagSection: String, CaseIterable {
        case bag = "Bag"
        case buying = "Buying"
        case selling = "Selling"
    }

    @FirestoreQuery(collectionPath: CollectionName.listings.rawValue) private var listings: [Listing]
    @FirestoreQuery(collectionPath: CollectionName.bagItems.rawValue, predicates: [.isEqualTo("ownerUID", Auth.auth().currentUser?.uid ?? "")]) private var bagItems: [BagItem]
    @FirestoreQuery(collectionPath: CollectionName.orders.rawValue, predicates: [.isEqualTo("buyerUID", Auth.auth().currentUser?.uid ?? "")]) private var buyingOrders: [Order]
    @FirestoreQuery(collectionPath: CollectionName.orders.rawValue, predicates: [.isEqualTo("sellerUID", Auth.auth().currentUser?.uid ?? "")]) private var sellingOrders: [Order]
    @State private var section = BagSection.bag
    @State private var chosenKinds: [String: OrderKind] = [:]

    var sortedBuyingOrders: [Order] {
        return buyingOrders.sorted { $0.createdAt > $1.createdAt }
    }

    var sortedSellingOrders: [Order] {
        return sellingOrders.sorted { $0.createdAt > $1.createdAt }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Section", selection: $section) {
                    ForEach(BagSection.allCases, id: \.self) { bagSection in
                        Text(bagSection.rawValue)
                            .tag(bagSection)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                if section == .bag {
                    List {
                        ForEach(bagItems) { bagItem in
                            VStack(alignment: .leading, spacing: 8) {
                                if let listing = listing(for: bagItem) {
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
                                            Text(listing.title)
                                                .font(FontName.baskervilleBold.size(15, relativeTo: .headline))
                                                .foregroundStyle(Color(.ink))
                                                .lineLimit(2)
                                            if kind(for: listing) == .buy {
                                                Text(listing.price.formatted(.currency(code: "USD")))
                                                    .foregroundStyle(Color(.muted))
                                            } else {
                                                Text("\(listing.rentPrice.formatted(.currency(code: "USD"))) for \(listing.rentDays) days")
                                                    .foregroundStyle(Color(.muted))
                                            }
                                            if listing.isSold {
                                                Text("No longer available")
                                                    .font(.caption)
                                                    .bold()
                                                    .foregroundStyle(Color(.burgundy))
                                            }
                                        }
                                    }

                                    if listing.canBuy && listing.canRent && !listing.isSold {
                                        HStack(spacing: 8) {
                                            ForEach(OrderKind.allCases, id: \.self) { orderKind in
                                                Button {
                                                    chosenKinds[listing.id ?? ""] = orderKind
                                                } label: {
                                                    ChipView(title: orderKind.rawValue, isSelected: kind(for: listing) == orderKind)
                                                }
                                                .buttonStyle(.plain)
                                            }
                                        }
                                    }

                                    Button(hasActiveOrder(for: listing) ? "Already requested" : "Request", systemImage: "paperplane") {
                                        requestOrder(bagItem, listing: listing)
                                    }
                                    .buttonStyle(.glassProminent)
                                    .tint(Color(.maroon))
                                    .disabled(listing.isSold || hasActiveOrder(for: listing))
                                } else {
                                    Text("No longer available. The seller removed this listing.")
                                        .foregroundStyle(Color(.muted))
                                }
                            }
                            .swipeActions {
                                Button("Remove", systemImage: "trash", role: .destructive) {
                                    removeFromBag(bagItem)
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                    .overlay {
                        if bagItems.isEmpty {
                            Text("Your bag is empty. Tap Add to bag on any listing.")
                                .foregroundStyle(Color(.muted))
                                .multilineTextAlignment(.center)
                                .padding()
                        }
                    }
                } else if section == .buying {
                    List {
                        ForEach(sortedBuyingOrders) { order in
                            NavigationLink {
                                OrderDetailView(startingOrder: order, isSeller: false)
                            } label: {
                                OrderRowView(order: order, otherPersonName: "Seller: \(order.sellerName)")
                            }
                            .swipeActions {
                                    if order.status == .requested {
                                        Button("Cancel", systemImage: "xmark", role: .destructive) {
                                            cancelOrder(order)
                                        }
                                    }
                                }
                        }
                    }
                    .listStyle(.plain)
                    .overlay {
                        if buyingOrders.isEmpty {
                            Text("No orders yet. Request something from your bag.")
                                .foregroundStyle(Color(.muted))
                                .multilineTextAlignment(.center)
                                .padding()
                        }
                    }
                } else {
                    List {
                        ForEach(sortedSellingOrders) { order in
                            NavigationLink {
                                OrderDetailView(startingOrder: order, isSeller: true)
                            } label: {
                                OrderRowView(order: order, otherPersonName: "Buyer: \(order.buyerName)")
                            }
                        }
                    }
                    .listStyle(.plain)
                    .overlay {
                        if sellingOrders.isEmpty {
                            Text("No requests yet. When someone requests one of your items, it shows up here.")
                                .foregroundStyle(Color(.muted))
                                .multilineTextAlignment(.center)
                                .padding()
                        }
                    }
                }
            }
            .font(FontName.baskerville.size(15, relativeTo: .subheadline))
            .navigationTitle("Bag")
        }
    }

    func listing(for bagItem: BagItem) -> Listing? {
        return listings.first { $0.id == bagItem.listingID }
    }

    func kind(for listing: Listing) -> OrderKind {
        if let chosenKind = chosenKinds[listing.id ?? ""] {
            return chosenKind
        } else if listing.canBuy {
            return .buy
        } else {
            return .rent
        }
    }

    func hasActiveOrder(for listing: Listing) -> Bool {
        return buyingOrders.contains { $0.listingID == listing.id && ($0.status == .requested || $0.status == .accepted) }
    }

    func requestOrder(_ bagItem: BagItem, listing: Listing) {
        guard let uid = Auth.auth().currentUser?.uid, let listingID = listing.id, let bagItemID = bagItem.id else {
            print("😡 ERROR: Could not request \(listing.title) because no one is signed in or an id is missing.")
            return
        }
        let orderKind = kind(for: listing)
        Task {
            do {
                let userSnapshot = try await Firestore.firestore().collection(CollectionName.users.rawValue).document(uid).getDocument()
                let me = try userSnapshot.data(as: AppUser.self)

                var order = Order()
                order.listingID = listingID
                order.listingTitle = listing.title
                order.listingImageURL = listing.imageURLs.first ?? ""
                order.buyerUID = uid
                order.buyerName = me.fullName
                order.sellerUID = listing.ownerUID
                order.sellerName = listing.sellerName
                order.kind = orderKind
                if orderKind == .buy {
                    order.price = listing.price
                } else {
                    order.price = listing.rentPrice
                    order.rentDays = listing.rentDays
                }
                order.pickupCode = String(Int.random(in: 1000...9999))

                let chatSnapshot = try await Firestore.firestore().collection(CollectionName.conversations.rawValue).document("\(listingID)_\(uid)").getDocument()
                if chatSnapshot.exists {
                    let conversation = try chatSnapshot.data(as: Conversation.self)
                    if let agreedPrice = conversation.agreedPrice {
                        order.price = agreedPrice
                    }
                }

                let data = try Firestore.Encoder().encode(order)
                try await Firestore.firestore().collection(CollectionName.orders.rawValue).document().setData(data)
                try await Firestore.firestore().collection(CollectionName.bagItems.rawValue).document(bagItemID).delete()
                section = .buying
            } catch {
                print("😡 ERROR: Could not request \(listing.title). \(error.localizedDescription)")
            }
        }
    }

    func removeFromBag(_ bagItem: BagItem) {
        guard let id = bagItem.id else {
            print("😡 ERROR: Tried to remove a bag item that has no id.")
            return
        }
        Task {
            do {
                try await Firestore.firestore().collection(CollectionName.bagItems.rawValue).document(id).delete()
            } catch {
                print("😡 ERROR: Could not remove an item from the bag. \(error.localizedDescription)")
            }
        }
    }

    func cancelOrder(_ order: Order) {
        guard let id = order.id else {
            print("😡 ERROR: Tried to cancel an order that has no id.")
            return
        }
        Task {
            do {
                try await Firestore.firestore().collection(CollectionName.orders.rawValue).document(id).delete()
            } catch {
                print("😡 ERROR: Could not cancel the order for \(order.listingTitle). \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    BagView()
}
