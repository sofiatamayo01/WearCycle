//
//  ListingDetailView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI
import FirebaseAuth

struct ListingDetailView: View {
    let listing: Listing
    @State private var photoIndex = 0

    var isMine: Bool {
        return listing.ownerUID == Auth.auth().currentUser?.uid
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
    }
}

#Preview {
    NavigationStack {
        ListingDetailView(listing: Listing.preview)
    }
}
