//
//  ListingDetailView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct ListingDetailView: View {
    let listing: Listing
    @FirestoreQuery(collectionPath: CollectionName.favorites.rawValue, predicates: [.isEqualTo("ownerUID", Auth.auth().currentUser?.uid ?? "")]) private var favorites: [Favorite]
    @FirestoreQuery(collectionPath: CollectionName.follows.rawValue, predicates: [.isEqualTo("ownerUID", Auth.auth().currentUser?.uid ?? "")]) private var follows: [Follow]
    @FirestoreQuery(collectionPath: CollectionName.bagItems.rawValue, predicates: [.isEqualTo("ownerUID", Auth.auth().currentUser?.uid ?? "")]) private var bagItems: [BagItem]
    @FirestoreQuery(collectionPath: CollectionName.reviews.rawValue, predicates: [.isEqualTo("sellerUID", "")]) private var sellerReviews: [Review]
    @State private var photoIndex = 0

    var isMine: Bool {
        return listing.ownerUID == Auth.auth().currentUser?.uid
    }

    var isFavorite: Bool {
        return favorites.contains { $0.listingID == listing.id }
    }

    var ratingText: String {
        if sellerReviews.isEmpty {
            return "No reviews yet"
        }
        var total = 0
        for review in sellerReviews {
            total += review.stars
        }
        let average = Double(total) / Double(sellerReviews.count)
        let word = sellerReviews.count == 1 ? "review" : "reviews"
        return "★ \(average.formatted(.number.precision(.fractionLength(1)))) · \(sellerReviews.count) \(word)"
    }

    var isInBag: Bool {
        return bagItems.contains { $0.listingID == listing.id }
    }

    var isFollowing: Bool {
        return follows.contains { $0.sellerUID == listing.ownerUID }
    }

    var newConversation: Conversation {
        var conversation = Conversation()
        conversation.buyerUID = Auth.auth().currentUser?.uid ?? ""
        conversation.sellerUID = listing.ownerUID
        conversation.sellerName = listing.sellerName
        conversation.participantUIDs = [conversation.buyerUID, listing.ownerUID]
        conversation.listingID = listing.id ?? ""
        conversation.listingTitle = listing.title
        conversation.listingImageURL = listing.imageURLs.first ?? ""
        return conversation
    }

    var detailRows: [[String]] {
        var rows = [["Category", listing.category.rawValue]]
        if !listing.style.isEmpty {
            rows.append(["Style", listing.style])
        }
        rows.append(["Size", listing.size.rawValue])
        rows.append(["Condition", listing.condition.rawValue])
        rows.append(["Color", listing.color.rawValue])
        return rows
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                TabView(selection: $photoIndex) {
                    ForEach(0..<listing.imageURLs.count, id: \.self) { index in
                        AsyncImage(url: URL(string: listing.imageURLs[index])) { image in
                            image
                                .resizable()
                                .scaledToFit()
                        } placeholder: {
                            ProgressView()
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(.page)
                .frame(height: 420)
                .background(Color(.blush))
                .clipShape(.rect(cornerRadius: 16))
                .overlay(alignment: .topTrailing) {
                    if listing.imageURLs.count > 1 {
                        Text("\(photoIndex + 1) / \(listing.imageURLs.count)")
                            .font(.caption)
                            .bold()
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color(.ink).opacity(0.7))
                            .clipShape(.rect(cornerRadius: 6))
                            .padding(10)
                    }
                }

                HStack(spacing: 8) {
                    if listing.canBuy {
                        Text("BUY")
                    }
                    if listing.canRent {
                        Text("RENT")
                    }
                    if listing.isSold {
                        Text("SOLD")
                    }
                }
                .font(.caption)
                .bold()
                .foregroundStyle(Color(.maroon))

                Text(listing.brand)
                    .foregroundStyle(Color(.muted))

                Text(listing.title)
                    .font(FontName.baskervilleBold.size(24, relativeTo: .title2))
                    .foregroundStyle(Color(.ink))

                if listing.canBuy {
                    Text(listing.price.formatted(.currency(code: "USD")))
                        .font(FontName.baskervilleBold.size(20, relativeTo: .title3))
                        .foregroundStyle(Color(.ink))
                }

                if listing.canRent {
                    Text("\(listing.rentPrice.formatted(.currency(code: "USD"))) for \(listing.rentDays) days")
                        .font(FontName.baskervilleBold.size(20, relativeTo: .title3))
                        .foregroundStyle(Color(.ink))
                }

                if listing.percentOff > 0 {
                    HStack(spacing: 8) {
                        Text(listing.originalPrice.formatted(.currency(code: "USD")))
                            .strikethrough()
                            .foregroundStyle(Color(.muted))
                        Text("\(listing.percentOff)% off")
                            .foregroundStyle(Color(.burgundy))
                    }
                }

                if !isMine {
                    HStack {
                        Button(isFavorite ? "Saved" : "Save", systemImage: isFavorite ? "heart.fill" : "heart") {
                            toggleFavorite()
                        }
                        .buttonStyle(.glassProminent)
                        .tint(Color(.maroon))

                        NavigationLink {
                            ChatView(conversation: newConversation)
                        } label: {
                            Text("Message seller")
                        }
                        .buttonStyle(.glassProminent)
                        .tint(Color(.burgundy))
                    }

                    if !listing.isSold {
                        Button(isInBag ? "In your bag" : "Add to bag", systemImage: isInBag ? "bag.fill" : "bag") {
                            toggleBag()
                        }
                        .buttonStyle(.glassProminent)
                        .tint(Color(.ink))
                    }
                }

                if !listing.details.isEmpty {
                    Text(listing.details)
                        .foregroundStyle(Color(.ink))
                }

                VStack(spacing: 8) {
                    ForEach(detailRows, id: \.self) { row in
                        HStack {
                            Text(row[0])
                                .foregroundStyle(Color(.muted))
                            Spacer()
                            Text(row[1])
                                .foregroundStyle(Color(.ink))
                        }
                    }
                }
                .padding()
                .background(Color.white)
                .clipShape(.rect(cornerRadius: 12))

                HStack(spacing: 8) {
                    Text(String(listing.sellerName.prefix(1)))
                        .font(.caption)
                        .bold()
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(Color(.maroon)))

                    VStack(alignment: .leading) {
                        Text("Posted by \(listing.sellerName)")
                            .font(FontName.kalam.size(15, relativeTo: .subheadline))
                            .foregroundStyle(Color(.ink))
                        Text("Listed \(listing.createdAt.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption)
                            .foregroundStyle(Color(.muted))
                        Text(ratingText)
                            .font(.caption)
                            .bold()
                            .foregroundStyle(Color(.burgundy))
                    }

                    if !isMine {
                        Spacer()
                        Button(isFollowing ? "Following" : "Follow") {
                            toggleFollow()
                        }
                        .buttonStyle(.glassProminent)
                        .tint(isFollowing ? Color(.muted) : Color(.maroon))
                    }
                }

                if isMine {
                    Text("This is your listing. Edit it in Your Closet.")
                        .font(.footnote)
                        .foregroundStyle(Color(.maroon))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.petal))
                        .clipShape(.rect(cornerRadius: 12))
                }
            }
            .padding()
        }
        .font(FontName.baskerville.size(17))
        .background(Color(.paper).ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .task {
            $sellerReviews.predicates = [.isEqualTo("sellerUID", listing.ownerUID)]
        }
    }

    func toggleFavorite() {
        guard let uid = Auth.auth().currentUser?.uid, let listingID = listing.id else {
            print("😡 ERROR: Could not save \(listing.title) because no one is signed in or it has no id.")
            return
        }
        let document = Firestore.firestore().collection(CollectionName.favorites.rawValue).document("\(uid)_\(listingID)")
        let wasFavorite = isFavorite
        Task {
            do {
                if wasFavorite {
                    try await document.delete()
                } else {
                    var favorite = Favorite()
                    favorite.ownerUID = uid
                    favorite.listingID = listingID
                    let data = try Firestore.Encoder().encode(favorite)
                    try await document.setData(data)
                }
            } catch {
                print("😡 ERROR: Could not update the favorite for \(listing.title). \(error.localizedDescription)")
            }
        }
    }

    func toggleBag() {
        guard let uid = Auth.auth().currentUser?.uid, let listingID = listing.id else {
            print("😡 ERROR: Could not add \(listing.title) to the bag because no one is signed in or it has no id.")
            return
        }
        let document = Firestore.firestore().collection(CollectionName.bagItems.rawValue).document("\(uid)_\(listingID)")
        let wasInBag = isInBag
        Task {
            do {
                if wasInBag {
                    try await document.delete()
                } else {
                    var bagItem = BagItem()
                    bagItem.ownerUID = uid
                    bagItem.listingID = listingID
                    let data = try Firestore.Encoder().encode(bagItem)
                    try await document.setData(data)
                }
            } catch {
                print("😡 ERROR: Could not update the bag for \(listing.title). \(error.localizedDescription)")
            }
        }
    }

    func toggleFollow() {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("😡 ERROR: Could not follow \(listing.sellerName) because no one is signed in.")
            return
        }
        let document = Firestore.firestore().collection(CollectionName.follows.rawValue).document("\(uid)_\(listing.ownerUID)")
        let wasFollowing = isFollowing
        Task {
            do {
                if wasFollowing {
                    try await document.delete()
                } else {
                    var follow = Follow()
                    follow.ownerUID = uid
                    follow.sellerUID = listing.ownerUID
                    follow.sellerName = listing.sellerName
                    let data = try Firestore.Encoder().encode(follow)
                    try await document.setData(data)
                }
            } catch {
                print("😡 ERROR: Could not update following \(listing.sellerName). \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    NavigationStack {
        ListingDetailView(listing: Listing.preview)
    }
}
