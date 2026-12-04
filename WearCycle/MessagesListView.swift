//
//  MessagesListView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct MessagesListView: View {
    @FirestoreQuery(collectionPath: CollectionName.conversations.rawValue, predicates: [.arrayContains("participantUIDs", Auth.auth().currentUser?.uid ?? "")]) private var conversations: [Conversation]

    var sortedConversations: [Conversation] {
        return conversations.sorted { $0.lastMessageAt > $1.lastMessageAt }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(sortedConversations) { conversation in
                    NavigationLink {
                        ChatView(conversation: conversation)
                    } label: {
                        HStack(spacing: 12) {
                            AsyncImage(url: URL(string: conversation.listingImageURL)) { image in
                                image
                                    .resizable()
                                    .scaledToFit()
                            } placeholder: {
                                ProgressView()
                            }
                            .frame(width: 50, height: 60)
                            .clipShape(.rect(cornerRadius: 8))

                            VStack(alignment: .leading, spacing: 2) {
                                HStack {
                                    Text(otherName(conversation))
                                        .font(FontName.baskervilleBold.size(16, relativeTo: .headline))
                                        .foregroundStyle(Color(.ink))
                                    Spacer()
                                    Text(conversation.lastMessageAt.formatted(.relative(presentation: .named)))
                                        .font(.caption)
                                        .foregroundStyle(Color(.muted))
                                }
                                Text(conversation.listingTitle)
                                    .font(.caption)
                                    .foregroundStyle(Color(.maroon))
                                    .lineLimit(1)
                                Text(conversation.lastMessage)
                                    .foregroundStyle(Color(.muted))
                                    .lineLimit(1)
                            }
                        }
                    }
                    .swipeActions {
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            deleteData(conversation)
                        }
                    }
                }
            }
            .listStyle(.plain)
            .font(FontName.baskerville.size(15, relativeTo: .subheadline))
            .navigationTitle("Messages")
            .overlay {
                if conversations.isEmpty {
                    Text("No messages yet. Tap Message seller on any listing to start a chat.")
                        .foregroundStyle(Color(.muted))
                        .multilineTextAlignment(.center)
                        .padding()
                }
            }
        }
    }

    func otherName(_ conversation: Conversation) -> String {
        if Auth.auth().currentUser?.uid == conversation.buyerUID {
            return conversation.sellerName
        } else {
            return conversation.buyerName
        }
    }

    func deleteData(_ conversation: Conversation) {
        guard let id = conversation.id else {
            print("😡 ERROR: Tried to delete a conversation that has no id.")
            return
        }
        Task {
            do {
                try await Firestore.firestore().collection(CollectionName.conversations.rawValue).document(id).delete()
            } catch {
                print("😡 ERROR: Could not delete the chat about \(conversation.listingTitle). \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    MessagesListView()
}
