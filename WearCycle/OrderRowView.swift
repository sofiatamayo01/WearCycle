//
//  OrderRowView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI

struct OrderRowView: View {
    let order: Order
    let otherPersonName: String

    var statusColor: Color {
        switch order.status {
        case .requested:
            return Color(.burgundy)
        case .accepted, .pickedUp, .returned:
            return Color(.maroon)
        case .declined, .cancelled:
            return Color(.muted)
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: order.listingImageURL)) { image in
                image
                    .resizable()
                    .scaledToFit()
            } placeholder: {
                ProgressView()
            }
            .frame(width: 50, height: 60)
            .clipShape(.rect(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 2) {
                Text(order.listingTitle)
                    .font(FontName.baskervilleBold.size(15, relativeTo: .headline))
                    .foregroundStyle(Color(.ink))
                    .lineLimit(1)
                Text(order.priceText)
                    .font(.caption)
                    .foregroundStyle(Color(.muted))
                Text(otherPersonName)
                    .font(FontName.kalam.size(13, relativeTo: .caption))
                    .foregroundStyle(Color(.muted))
                Text(order.status.label)
                    .font(.caption)
                    .bold()
                    .foregroundStyle(statusColor)
            }
        }
    }
}

#Preview {
    OrderRowView(order: Order.preview, otherPersonName: "Lauren Craven")
        .padding()
}
