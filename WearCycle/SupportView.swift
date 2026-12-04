//
//  SupportView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI

struct SupportView: View {
    var body: some View {
        List {
            ForEach(SupportPage.allCases, id: \.self) { page in
                NavigationLink {
                    InfoPageView(page: page)
                } label: {
                    HStack {
                        Image(systemName: page.symbol)
                            .foregroundStyle(Color(.maroon))
                        Text(page.rawValue)
                    }
                }
            }
        }
        .listStyle(.plain)
        .font(FontName.baskerville.size(17))
        .navigationTitle("Support")
    }
}

#Preview {
    NavigationStack {
        SupportView()
    }
}

