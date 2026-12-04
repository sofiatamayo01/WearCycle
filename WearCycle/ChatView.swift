//
//  ChatView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct ChatView: View {
    @State var conversation: Conversation
    @FirestoreQuery(collectionPath: CollectionName.messages.rawValue, predicates: [.isEqualTo("conversationID", ""), .arrayContains("participantUIDs", Auth.auth().currentUser?.uid ?? "")]) private var messages: [Message]
    @State private var newText = ""
    @State private var editingMessage: Message?

    var myUID: String {
        return Auth.auth().currentUser?.uid ?? ""
    }

    var otherName: String {
        if myUID == conversation.buyerUID {
            return conversation.sellerName
        } else {
            return conversation.buyerName
        }
    }

    var sortedMessages: [Message] {
        return messages.sorted { $0.sentAt < $1.sentAt }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(sortedMessages) { message in
                        MessageBubbleView(message: message, isMine: message.senderUID == myUID)
                            .contextMenu {
                                if message.senderUID == myUID {
                                    Button("Edit", systemImage: "pencil") {
                                        editingMessage = message
                                        newText = message.text
                                    }
                                    Button("Delete", systemImage: "trash", role: .destructive) {
                                        deleteMessage(message)
                                    }
                                }
                            }
                    }
                }
                .padding()
            }
            .defaultScrollAnchor(.bottom)

            if editingMessage != nil {
                HStack {
                    Text("Editing your message")
                        .font(.caption)
                        .foregroundStyle(Color(.maroon))
                    Spacer()
                    Button("Stop editing") {
                        editingMessage = nil
                        newText = ""
                    }
                    .font(.caption)
                    .tint(Color(.maroon))
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }

            HStack {
                TextField("Message", text: $newText, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                Button(editingMessage == nil ? "Send" : "Save", systemImage: editingMessage == nil ? "paperplane.fill" : "checkmark") {
                    if editingMessage == nil {
                        sendMessage()
                    } else {
                        saveEdit()
                    }
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.glassProminent)
                .tint(Color(.maroon))
                .disabled(newText.isEmpty)
            }
            .padding()
            .background(Color.white)
        }
        .font(FontName.baskerville.size(16, relativeTo: .body))
        .background(Color(.paper))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: 8) {
                    AsyncImage(url: URL(string: conversation.listingImageURL)) { image in
                        image
                            .resizable()
                            .scaledToFit()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(width: 32, height: 32)
                    .clipShape(.rect(cornerRadius: 6))

                    VStack(alignment: .leading) {
                        Text(otherName.isEmpty ? "New message" : otherName)
                            .font(FontName.baskervilleBold.size(15, relativeTo: .headline))
                        Text(conversation.listingTitle)
                            .font(.caption)
                            .foregroundStyle(Color(.muted))
                            .lineLimit(1)
                    }
                }
            }
        }
        .task {
            $messages.predicates = [.isEqualTo("conversationID", conversation.documentID), .arrayContains("participantUIDs", myUID)]
        }
    }

    func sendMessage() {
        guard !myUID.isEmpty else {
            print("😡 ERROR: No one is signed in, so the message could not be sent.")
            return
        }
        let textToSend = newText
        newText = ""
        Task {
            do {
                if myUID == conversation.buyerUID && conversation.buyerName.isEmpty {
                    let snapshot = try await Firestore.firestore().collection(CollectionName.users.rawValue).document(myUID).getDocument()
                    let me = try snapshot.data(as: AppUser.self)
                    conversation.buyerName = me.fullName
                }

                var message = Message()
                message.conversationID = conversation.documentID
                message.participantUIDs = conversation.participantUIDs
                message.senderUID = myUID
                message.text = textToSend
                let messageData = try Firestore.Encoder().encode(message)
                try await Firestore.firestore().collection(CollectionName.messages.rawValue).document().setData(messageData)

                conversation.lastMessage = textToSend
                conversation.lastMessageAt = Date()
                let conversationData = try Firestore.Encoder().encode(conversation)
                try await Firestore.firestore().collection(CollectionName.conversations.rawValue).document(conversation.documentID).setData(conversationData)
            } catch {
                print("😡 ERROR: Could not send a message about \(conversation.listingTitle). \(error.localizedDescription)")
                newText = textToSend
            }
        }
    }

    func saveEdit() {
        guard let messageToEdit = editingMessage, let id = messageToEdit.id else {
            print("😡 ERROR: Tried to edit a message that has no id.")
            return
        }
        var updatedMessage = messageToEdit
        updatedMessage.text = newText
        updatedMessage.isEdited = true
        editingMessage = nil
        newText = ""
        Task {
            do {
                let data = try Firestore.Encoder().encode(updatedMessage)
                try await Firestore.firestore().collection(CollectionName.messages.rawValue).document(id).setData(data)
            } catch {
                print("😡 ERROR: Could not edit a message about \(conversation.listingTitle). \(error.localizedDescription)")
            }
        }
    }

    func deleteMessage(_ message: Message) {
        guard let id = message.id else {
            print("😡 ERROR: Tried to delete a message that has no id.")
            return
        }
        Task {
            do {
                try await Firestore.firestore().collection(CollectionName.messages.rawValue).document(id).delete()
            } catch {
                print("😡 ERROR: Could not delete a message about \(conversation.listingTitle). \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    NavigationStack {
        ChatView(conversation: Conversation())
    }
}
