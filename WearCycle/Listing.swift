//
//  Listing.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import Foundation
import FirebaseFirestore

struct Listing: Codable, Identifiable {
    @DocumentID var id: String?
    var ownerUID = ""
    var sellerName = ""
    var brand = ""
    var title = ""
    var details = ""
    var audience = Audience.women
    var category = Category.tops
    var style = ""
    var color = ItemColor.black
    var size = ItemSize.m
    var condition = Condition.likeNew
    var canBuy = true
    var canRent = false
    var price = 0.0
    var originalPrice = 0.0
    var rentPrice = 0.0
    var rentDays = 15
    var goingOut = false
    var gameDay = false
    var imageURLs: [String] = []
    var createdAt = Date()
    var isSold = false

    var percentOff: Int {
        let askingPrice = canBuy ? price : rentPrice
        if originalPrice > askingPrice && askingPrice > 0 {
            return Int((originalPrice - askingPrice) / originalPrice * 100)
        } else {
            return 0
        }
    }
}

extension Listing {
    static var preview: Listing {
        var listing = Listing()
        listing.sellerName = "Lauren Craven"
        listing.brand = "Free People"
        listing.title = "Free People Babydoll Cami"
        listing.price = 25
        listing.originalPrice = 68
        listing.canRent = true
        listing.rentPrice = 10
        return listing
    }
}
