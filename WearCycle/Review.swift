//
//  Review.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import Foundation
import FirebaseFirestore

struct Review: Codable, Identifiable {
    @DocumentID var id: String?
    var sellerUID = ""
    var reviewerUID = ""
    var reviewerName = ""
    var orderID = ""
    var stars = 5
    var comment = ""
    var createdAt = Date()
}
