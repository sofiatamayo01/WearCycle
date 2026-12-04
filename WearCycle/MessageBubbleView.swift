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

    var body: some View {
        HStack {
            if isMine {
                Spacer(minLength: 40)
            }
            VStack(alignment: isMine ? .trailing : .leading, spacing: 2) {
                Text(message.text)
                    .foregroundStyle(isMine ? Color.white : Color(.ink))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(isMine ? Color(.maroon) : Color.white)
                    .clipShape(.rect(cornerRadius: 16))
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
