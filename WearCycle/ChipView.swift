//
//  ChipView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI

struct ChipView: View {
    let title: String
    let isSelected: Bool

    var body: some View {
        Text(title)
            .font(FontName.baskerville.size(14, relativeTo: .subheadline))
            .foregroundStyle(isSelected ? Color.white : Color(.ink))
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? Color(.maroon) : Color.white)
            .clipShape(.rect(cornerRadius: 18))
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color(.line), lineWidth: 1)
            }
    }
}

#Preview {
    HStack {
        ChipView(title: "New In", isSelected: true)
        ChipView(title: "Tops", isSelected: false)
    }
}
