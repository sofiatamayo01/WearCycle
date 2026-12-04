//
//  OfferView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI

struct OfferView: View {
    let onSend: (Double) -> Void
    @State private var amount = 0.0
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Make an offer")
                .font(FontName.baskervilleBold.size(22, relativeTo: .title2))
                .foregroundStyle(Color(.ink))

            Text("The other person can accept it, decline it, or send back a different price.")
                .foregroundStyle(Color(.muted))

            HStack {
                Text("$")
                    .font(FontName.baskervilleBold.size(22, relativeTo: .title2))
                TextField("0", value: $amount, format: .number)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
            }

            Spacer()
        }
        .padding()
        .font(FontName.baskerville.size(17))
        .background(Color(.paper).ignoresSafeArea())
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(role: .cancel) {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(role: .confirm) {
                    onSend(amount)
                    dismiss()
                }
                .disabled(amount <= 0)
            }
        }
    }
}

#Preview {
    NavigationStack {
        OfferView { amount in
            print("Offered \(amount)")
        }
    }
}
