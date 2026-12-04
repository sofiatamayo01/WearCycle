//
//  FilterView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI

struct FilterView: View {
    @Binding var filters: ListingFilters
    let audience: Audience
    @Environment(\.dismiss) private var dismiss

    var styleGroups: [Category] {
        if audience == .dorm {
            return [.dormDecor, .dormEssentials]
        } else {
            return [.pants, .denim, .tops, .sweaters, .accessories]
        }
    }

    var priceText: String {
        if filters.maxPrice >= 300 {
            return "Any price ($300+)"
        } else {
            return "Up to \(filters.maxPrice.formatted(.currency(code: "USD")))"
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(styleGroups, id: \.self) { category in
                    Text(category.filterTitle)
                        .font(FontName.baskervilleBold.size(17, relativeTo: .headline))
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 110))], alignment: .leading, spacing: 8) {
                        ForEach(category.styles, id: \.self) { style in
                            Button {
                                toggleStyle(style)
                            } label: {
                                ChipView(title: style, isSelected: filters.styles.contains(style))
                            }
                        }
                    }
                }

                Text("Color")
                    .font(FontName.baskervilleBold.size(17, relativeTo: .headline))
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 110))], alignment: .leading, spacing: 8) {
                    ForEach(ItemColor.allCases, id: \.self) { color in
                        Button {
                            toggleColor(color)
                        } label: {
                            ChipView(title: color.rawValue, isSelected: filters.colors.contains(color))
                        }
                    }
                }

                Text("Size")
                    .font(FontName.baskervilleBold.size(17, relativeTo: .headline))
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 70))], alignment: .leading, spacing: 8) {
                    ForEach(ItemSize.allCases, id: \.self) { size in
                        Button {
                            toggleSize(size)
                        } label: {
                            ChipView(title: size.rawValue, isSelected: filters.sizes.contains(size))
                        }
                    }
                }

                Text("Condition")
                    .font(FontName.baskervilleBold.size(17, relativeTo: .headline))
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 130))], alignment: .leading, spacing: 8) {
                    ForEach(Condition.allCases, id: \.self) { condition in
                        Button {
                            toggleCondition(condition)
                        } label: {
                            ChipView(title: condition.rawValue, isSelected: filters.conditions.contains(condition))
                        }
                    }
                }

                Text("Available for")
                    .font(FontName.baskervilleBold.size(17, relativeTo: .headline))
                HStack(spacing: 8) {
                    Button {
                        filters.canBuy = !filters.canBuy
                    } label: {
                        ChipView(title: "Buy", isSelected: filters.canBuy)
                    }
                    Button {
                        filters.canRent = !filters.canRent
                    } label: {
                        ChipView(title: "Rent", isSelected: filters.canRent)
                    }
                }

                Text("Maximum price")
                    .font(FontName.baskervilleBold.size(17, relativeTo: .headline))
                Text(priceText)
                    .foregroundStyle(Color(.ink))
                Slider(value: $filters.maxPrice, in: 10...300, step: 10)
                    .tint(Color(.maroon))
                HStack {
                    Text("$10")
                    Spacer()
                    Text("$300+")
                }
                .font(.caption)
                .foregroundStyle(Color(.muted))

                Button("Clear all", systemImage: "xmark.circle") {
                    filters = ListingFilters()
                }
                .buttonStyle(.glassProminent)
                .tint(Color(.maroon))
                .disabled(filters.activeCount == 0)
                .padding(.top)
            }
            .padding()
        }
        .font(FontName.baskerville.size(15, relativeTo: .subheadline))
        .background(Color(.paper).ignoresSafeArea())
        .navigationTitle("Refine your search")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(role: .confirm) {
                    dismiss()
                }
            }
        }
    }

    func toggleStyle(_ style: String) {
        if filters.styles.contains(style) {
            filters.styles.removeAll { $0 == style }
        } else {
            filters.styles.append(style)
        }
    }

    func toggleColor(_ color: ItemColor) {
        if filters.colors.contains(color) {
            filters.colors.removeAll { $0 == color }
        } else {
            filters.colors.append(color)
        }
    }

    func toggleSize(_ size: ItemSize) {
        if filters.sizes.contains(size) {
            filters.sizes.removeAll { $0 == size }
        } else {
            filters.sizes.append(size)
        }
    }

    func toggleCondition(_ condition: Condition) {
        if filters.conditions.contains(condition) {
            filters.conditions.removeAll { $0 == condition }
        } else {
            filters.conditions.append(condition)
        }
    }
}

#Preview {
    NavigationStack {
        FilterView(filters: .constant(ListingFilters()), audience: .women)
    }
}
