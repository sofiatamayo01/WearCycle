//
//  HomeHeaderView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI

struct HomeHeaderView: View {
    enum TrustPoint: CaseIterable {
        case studentsOnly, pickupNearby, closetWorthy

        var symbol: String {
            switch self {
            case .studentsOnly:
                return "checkmark.shield"
            case .pickupNearby:
                return "mappin.circle"
            case .closetWorthy:
                return "star"
            }
        }

        var title: String {
            switch self {
            case .studentsOnly:
                return "Students only"
            case .pickupNearby:
                return "Pickup nearby"
            case .closetWorthy:
                return "Closet-worthy finds"
            }
        }

        var subtitle: String {
            switch self {
            case .studentsOnly:
                return "Verified .edu accounts"
            case .pickupNearby:
                return "No boxes, no shipping"
            case .closetWorthy:
                return "Rated campus sellers"
            }
        }
    }

    let studentCount: Int

    var body: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading) {
                    Text("YOUR CAMPUS.")
                    Text("YOUR CLOSET.")
                }
                .font(FontName.bodoniBold.size(34, relativeTo: .largeTitle))
                .foregroundStyle(.white)

                Text("Shop and rent from verified students, then pick up right on campus.")
                    .foregroundStyle(.white.opacity(0.9))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
            .background(Color(.maroon))

            HStack(alignment: .top) {
                ForEach(TrustPoint.allCases, id: \.self) { point in
                    VStack(spacing: 4) {
                        Image(systemName: point.symbol)
                            .font(.title3)
                            .foregroundStyle(Color(.maroon))
                        Text(point.title)
                            .font(FontName.baskervilleBold.size(13, relativeTo: .footnote))
                            .foregroundStyle(Color(.ink))
                        Text(point.subtitle)
                            .font(FontName.baskerville.size(11, relativeTo: .caption2))
                            .foregroundStyle(Color(.muted))
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal)

            VStack(spacing: 2) {
                Text("\(studentCount)")
                    .font(FontName.bodoniBold.size(34, relativeTo: .largeTitle))
                    .foregroundStyle(Color(.maroon))
                Text("BC STUDENTS SIGNED UP")
                    .font(.caption)
                    .bold()
                    .foregroundStyle(Color(.muted))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color(.petal))
            .accessibilityElement(children: .combine)
        }
    }
}

#Preview {
    HomeHeaderView(studentCount: 73)
}
