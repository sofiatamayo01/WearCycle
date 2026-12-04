//
//  SavedTypes.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import Foundation
import FirebaseFirestore

struct Favorite: Codable, Identifiable {
    @DocumentID var id: String?
    var ownerUID = ""
    var listingID = ""
}

struct Follow: Codable, Identifiable {
    @DocumentID var id: String?
    var ownerUID = ""
    var sellerUID = ""
    var sellerName = ""
}

struct BagItem: Codable, Identifiable {
    @DocumentID var id: String?
    var ownerUID = ""
    var listingID = ""
}
