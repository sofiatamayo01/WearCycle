//
//  ListingCardView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI

struct ListingCardView: View {
    let listing: Listing

    var isJustIn: Bool {
        return listing.createdAt > Date().addingTimeInterval(-7 * 24 * 60 * 60)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            AsyncImage(url: URL(string: listing.imageURLs.first ?? "")) { image in
                image
                    .resizable()
                    .scaledToFit()
            } placeholder: {
                ProgressView()
            }
            .frame(maxWidth: .infinity)
            .frame(height: 200)
            .background(Color(.blush))
            .clipShape(.rect(cornerRadius: 12))
            .overlay(alignment: .topLeading) {
                HStack(spacing: 6) {
                    if listing.canBuy {
                        Text("BUY")
                    }
                    if listing.canRent {
                        Text("RENT")
                    }
                    if isJustIn {
                        Text("JUST IN")
                    }
                }
                .font(.caption2)
                .bold()
                .foregroundStyle(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(.maroon))
                .clipShape(.rect(cornerRadius: 6))
                .padding(8)
            }

            Text(listing.brand)
                .font(.caption)
                .foregroundStyle(Color(.muted))
                .lineLimit(1)

            Text(listing.title)
                .foregroundStyle(Color(.ink))
                .lineLimit(2)

            if listing.canBuy {
                Text(listing.price.formatted(.currency(code: "USD")))
                    .font(FontName.baskervilleBold.size(15, relativeTo: .subheadline))
                    .foregroundStyle(Color(.ink))
            }

            if listing.canRent {
                Text("\(listing.rentPrice.formatted(.currency(code: "USD"))) for \(listing.rentDays) days")
                    .font(FontName.baskervilleBold.size(15, relativeTo: .subheadline))
                    .foregroundStyle(Color(.ink))
            }

            if listing.percentOff > 0 {
                HStack(spacing: 6) {
                    Text(listing.originalPrice.formatted(.currency(code: "USD")))
                        .strikethrough()
                        .foregroundStyle(Color(.muted))
                    Text("\(listing.percentOff)% off")
                        .foregroundStyle(Color(.burgundy))
                }
                .font(.caption)
            }

            HStack(spacing: 6) {
                Text(String(listing.sellerName.prefix(1)))
                    .font(.caption)
                    .bold()
                    .foregroundStyle(.white)
                    .frame(width: 24, height: 24)
                    .background(Circle().fill(Color(.maroon)))

                Text("Posted by \(listing.sellerName)")
                    .font(FontName.kalam.size(13, relativeTo: .caption))
                    .foregroundStyle(Color(.muted))
                    .lineLimit(1)
            }
        }
    }
}

#Preview {
    ListingCardView(listing: Listing.preview)
        .frame(width: 180)
        .padding()
}
