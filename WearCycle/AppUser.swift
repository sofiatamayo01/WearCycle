//
//  AppUser.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import Foundation
import FirebaseFirestore

struct AppUser: Codable, Identifiable {
    @DocumentID var id: String?
    var fullName = ""
    var username = ""
    var email = ""
    var joined = Date()
    var venmoHandle: String?
}
