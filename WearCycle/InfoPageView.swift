//
//  InfoPageView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI

struct InfoPageView: View {
    let page: SupportPage

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Image(systemName: page.symbol)
                    .font(.largeTitle)
                    .foregroundStyle(Color(.maroon))

                ForEach(page.paragraphs, id: \.self) { paragraph in
                    Text(paragraph)
                        .foregroundStyle(Color(.ink))
                }

                if page == .contact, let mailURL = URL(string: "mailto:\(SupportPage.contactEmail)") {
                    Link("Email us", destination: mailURL)
                        .buttonStyle(.glassProminent)
                        .tint(Color(.maroon))
                }

                if page.opensWebsite, let websiteURL = URL(string: SupportPage.websiteAddress) {
                    Link("Read it on WearCycle.com", destination: websiteURL)
                        .buttonStyle(.glassProminent)
                        .tint(Color(.maroon))
                }
            }
            .padding()
        }
        .font(FontName.baskerville.size(17))
        .background(Color(.paper))
        .navigationTitle(page.rawValue)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        InfoPageView(page: .howItWorks)
    }
}
