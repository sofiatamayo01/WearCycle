//
//  MessageBubbleView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI

struct MessageBubbleView: View {
    let message: Message
    let isMine: Bool

    var timeText: String {
        let time = message.sentAt.formatted(date: .omitted, time: .shortened)
        if message.isEdited {
            return time + " · Edited"
        } else {
            return time
        }
    }

    var offerStatusText: String {
        if message.offerStatus == .accepted {
            return "Accepted ✓"
        } else if message.offerStatus == .declined {
            return "Declined"
        } else {
            return "Waiting for a reply"
        }
    }

    var body: some View {
        HStack {
            if isMine {
                Spacer(minLength: 40)
            }
            VStack(alignment: isMine ? .trailing : .leading, spacing: 2) {
                if let amount = message.offerAmount {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Image(systemName: "tag.fill")
                            Text("Offer \(amount.formatted(.currency(code: "USD")))")
                                .font(FontName.baskervilleBold.size(17, relativeTo: .headline))
                        }
                        Text(offerStatusText)
                            .font(.caption)
                    }
                    .foregroundStyle(isMine ? Color.white : Color(.ink))
                    .padding(12)
                    .background(isMine ? Color(.burgundy) : Color(.petal))
                    .clipShape(.rect(cornerRadius: 16))
                } else {
                    Text(message.text)
                        .foregroundStyle(isMine ? Color.white : Color(.ink))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(isMine ? Color(.maroon) : Color.white)
                        .clipShape(.rect(cornerRadius: 16))
                }
                Text(timeText)
                    .font(.caption2)
                    .foregroundStyle(Color(.muted))
            }
            if !isMine {
                Spacer(minLength: 40)
            }
        }
    }
}

#Preview {
    VStack {
        MessageBubbleView(message: Message.preview, isMine: true)
        MessageBubbleView(message: Message.preview, isMine: false)
    }
    .padding()
    .background(Color(.paper))
}
