//
//  HomeView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct HomeView: View {
    enum ShopSection: String, CaseIterable {
        case newIn = "New In"
        case goingOut = "Going Out"
        case gameDay = "Game Day"
        case dresses = "Dresses"
        case tops = "Tops"
        case denim = "Denim"
        case pants = "Pants"
        case sweaters = "Sweaters"
        case shoes = "Shoes"
        case accessories = "Accessories"
        case dormDecor = "Dorm decor"
        case dormEssentials = "Dorm essentials"

        var category: Category? {
            switch self {
            case .newIn, .goingOut, .gameDay:
                return nil
            case .dresses:
                return .dresses
            case .tops:
                return .tops
            case .denim:
                return .denim
            case .pants:
                return .pants
            case .sweaters:
                return .sweaters
            case .shoes:
                return .shoes
            case .accessories:
                return .accessories
            case .dormDecor:
                return .dormDecor
            case .dormEssentials:
                return .dormEssentials
            }
        }
    }

    enum QuickFilter: String, CaseIterable {
        case all = "All"
        case buyNow = "Buy now"
        case rent = "Rent"
        case under50 = "Under $50"
    }

    @FirestoreQuery(collectionPath: CollectionName.listings.rawValue) private var listings: [Listing]
    @FirestoreQuery(collectionPath: CollectionName.users.rawValue) private var users: [AppUser]
    @FirestoreQuery(collectionPath: CollectionName.favorites.rawValue, predicates: [.isEqualTo("ownerUID", Auth.auth().currentUser?.uid ?? "")]) private var favorites: [Favorite]
    @State private var audience = Audience.women
    @State private var section = ShopSection.newIn
    @State private var quickFilter = QuickFilter.all
    @State private var searchText = ""
    @State private var filters = ListingFilters()
    @State private var filtersArePresented = false

    var sections: [ShopSection] {
        if audience == .dorm {
            return [.newIn, .dormDecor, .dormEssentials]
        } else {
            return [.newIn, .goingOut, .gameDay, .dresses, .tops, .denim, .pants, .sweaters, .shoes, .accessories]
        }
    }

    var headingText: String {
        if section == .newIn {
            return "\(audience.rawValue.uppercased()) · JUST LISTED"
        } else {
            return "\(audience.rawValue.uppercased()) · \(section.rawValue.uppercased())"
        }
    }

    var subheadingText: String {
        if audience == .dorm {
            return "Fresh from dorm rooms"
        } else {
            return "Fresh from \(audience.rawValue.lowercased())'s closets"
        }
    }

    var shownListings: [Listing] {
        let twoWeeksAgo = Date().addingTimeInterval(-14 * 24 * 60 * 60)
        var results = listings.filter { !$0.isSold && $0.audience == audience }

        if section == .newIn {
            results = results.filter { $0.createdAt > twoWeeksAgo }
        } else if section == .goingOut {
            results = results.filter { $0.goingOut }
        } else if section == .gameDay {
            results = results.filter { $0.gameDay }
        } else if let category = section.category {
            results = results.filter { $0.category == category }
        }

        if quickFilter == .buyNow {
            results = results.filter { $0.canBuy }
        } else if quickFilter == .rent {
            results = results.filter { $0.canRent }
        } else if quickFilter == .under50 {
            results = results.filter { ($0.canBuy && $0.price < 50) || ($0.canRent && $0.rentPrice < 50) }
        }

        results = results.filter { filters.matches($0) }

        if !searchText.isEmpty {
            results = results.filter { $0.title.localizedStandardContains(searchText) || $0.brand.localizedStandardContains(searchText) || $0.sellerName.localizedStandardContains(searchText) }
        }

        return results.sorted { $0.createdAt > $1.createdAt }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Picker("Shop for", selection: $audience) {
                        ForEach(Audience.allCases, id: \.self) { audience in
                            Text(audience.rawValue)
                                .tag(audience)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    HomeHeaderView(studentCount: users.count)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(headingText)
                            .font(.caption)
                            .bold()
                            .foregroundStyle(Color(.maroon))
                        Text(subheadingText)
                            .font(FontName.baskervilleBold.size(22, relativeTo: .title2))
                            .foregroundStyle(Color(.ink))
                    }
                    .padding(.horizontal)

                    ScrollView(.horizontal) {
                        HStack(spacing: 8) {
                            ForEach(sections, id: \.self) { shopSection in
                                Button {
                                    section = shopSection
                                } label: {
                                    ChipView(title: shopSection.rawValue, isSelected: section == shopSection)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    ScrollView(.horizontal) {
                        HStack(spacing: 8) {
                            Button {
                                filtersArePresented = true
                            } label: {
                                ChipView(title: filters.activeCount == 0 ? "Filters" : "Filters (\(filters.activeCount))", isSelected: filters.activeCount > 0)
                            }
                            ForEach(QuickFilter.allCases, id: \.self) { filter in
                                Button {
                                    quickFilter = filter
                                } label: {
                                    ChipView(title: filter.rawValue, isSelected: quickFilter == filter)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 160))], spacing: 20) {
                        ForEach(shownListings) { listing in
                            NavigationLink {
                                ListingDetailView(listing: listing)
                            } label: {
                                ListingCardView(listing: listing)
                            }
                            .overlay(alignment: .topTrailing) {
                                if listing.ownerUID != Auth.auth().currentUser?.uid {
                                    Button(isFavorite(listing) ? "Saved" : "Save item", systemImage: isFavorite(listing) ? "heart.fill" : "heart") {
                                        toggleFavorite(listing)
                                    }
                                    .labelStyle(.iconOnly)
                                    .font(.title3)
                                    .foregroundStyle(Color(.maroon))
                                    .padding(8)
                                    .background(Circle().fill(Color.white.opacity(0.9)))
                                    .padding(6)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)

                    if shownListings.isEmpty {
                        Text("Nothing here yet. Try another category, or be the first to list something.")
                            .foregroundStyle(Color(.muted))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                }
                .padding(.vertical)
            }
            .font(FontName.baskerville.size(15, relativeTo: .subheadline))
            .background(Color(.paper))
            .searchable(text: $searchText, prompt: "Search your campus closet")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    LogoView(points: 22)
                }
            }
            .sheet(isPresented: $filtersArePresented) {
                NavigationStack {
                    FilterView(filters: $filters, audience: audience)
                }
            }
            .onChange(of: audience) {
                section = .newIn
                filters.styles = []
            }
        }
    }

    func isFavorite(_ listing: Listing) -> Bool {
        return favorites.contains { $0.listingID == listing.id }
    }

    func toggleFavorite(_ listing: Listing) {
        guard let uid = Auth.auth().currentUser?.uid, let listingID = listing.id else {
            print("😡 ERROR: Could not save \(listing.title) because no one is signed in or it has no id.")
            return
        }
        let document = Firestore.firestore().collection(CollectionName.favorites.rawValue).document("\(uid)_\(listingID)")
        let wasFavorite = isFavorite(listing)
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
}

#Preview {
    HomeView()
}
