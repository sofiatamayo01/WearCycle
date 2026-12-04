//
//  ChatTypes.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import Foundation
import FirebaseFirestore

enum OfferStatus: String, Codable {
    case pending, accepted, declined
}

struct Conversation: Codable, Identifiable {
    @DocumentID var id: String?
    var buyerUID = ""
    var buyerName = ""
    var sellerUID = ""
    var sellerName = ""
    var participantUIDs: [String] = []
    var listingID = ""
    var listingTitle = ""
    var listingImageURL = ""
    var lastMessage = ""
    var lastMessageAt = Date()
    var agreedPrice: Double?

    var documentID: String {
        return "\(listingID)_\(buyerUID)"
    }
}

struct Message: Codable, Identifiable {
    @DocumentID var id: String?
    var conversationID = ""
    var participantUIDs: [String] = []
    var senderUID = ""
    var text = ""
    var sentAt = Date()
    var isEdited = false
    var offerAmount: Double?
    var offerStatus: OfferStatus?
}

extension Message {
    static var preview: Message {
        var message = Message()
        message.text = "Hi! Is this still available?"
        return message
    }
}

