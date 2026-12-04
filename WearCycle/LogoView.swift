//
//  LogoView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI

struct LogoView: View {
    var points: CGFloat = 28

    var body: some View {
        HStack(spacing: 0) {
            Text("WEAR")
                .foregroundStyle(Color(.ink))
            Text("CYCLE")
                .foregroundStyle(Color(.maroon))
        }
        .font(FontName.bodoniBold.size(points, relativeTo: .largeTitle))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("WearCycle")
    }
}

#Preview {
    VStack(spacing: 20) {
        LogoView()
        LogoView(points: 44)
        Text("Fresh from women's closets")
            .font(FontName.baskerville.size(17))
            .foregroundStyle(Color(.ink))
        Text("Posted by Lauren")
            .font(FontName.kalam.size(15, relativeTo: .caption))
            .foregroundStyle(Color(.muted))
    }
    .padding()
    .background(Color(.paper))
}
