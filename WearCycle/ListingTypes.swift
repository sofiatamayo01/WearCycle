//
//  ListingTypes.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import Foundation

enum Audience: String, Codable, CaseIterable {
    case women = "Women"
    case men = "Men"
    case dorm = "Dorm"
}

enum Category: String, Codable, CaseIterable {
    case dresses = "Dresses"
    case tops = "Tops"
    case denim = "Denim"
    case pants = "Pants"
    case sweaters = "Sweaters"
    case shoes = "Shoes"
    case accessories = "Accessories"
    case dormDecor = "Dorm decor"
    case dormEssentials = "Dorm essentials"

    var styles: [String] {
        switch self {
        case .dresses, .shoes:
            return []
        case .tops:
            return ["Going out", "Baby tee", "Tank", "Tube top", "Blouse", "Button-down", "Bodysuit", "Graphic tee"]
        case .denim:
            return ["Low rise", "Mid rise", "High rise", "Skinny", "Straight", "Mom", "Boyfriend", "Bootcut"]
        case .pants:
            return ["Straight leg", "Wide leg", "Flare", "Cargo", "Linen", "Leggings", "Skirts", "Shorts"]
        case .sweaters:
            return ["Crewneck", "Cardigan", "Quarter zip", "Turtleneck", "Hoodie", "Cable knit", "Vest", "Oversized"]
        case .accessories:
            return ["Jewelry", "Bags", "Fragrance", "Hair accessories", "Sunglasses", "Hats", "Belts", "Scarves"]
        case .dormDecor:
            return ["Rugs", "Lamps", "String lights", "Wall art", "Throw pillows", "Blankets", "Mirrors", "Headboards"]
        case .dormEssentials:
            return ["Vacuums", "Fans", "Storage bins", "Drawer organizers", "Laundry baskets", "Mini fridges", "Coffee makers", "Desk organizers"]
        }
    }
}

enum ItemSize: String, Codable, CaseIterable {
    case xxs = "XXS", xs = "XS", s = "S", m = "M", l = "L", xl = "XL", xxl = "XXL", oneSize = "OS"
}

enum Condition: String, Codable, CaseIterable {
    case newWithTags = "New with tags"
    case likeNew = "Like new"
    case good = "Good"
    case fair = "Fair"
}

enum ItemColor: String, Codable, CaseIterable {
    case burgundy = "Burgundy", black = "Black", white = "White", blue = "Blue", green = "Green", pink = "Pink", brown = "Brown", gold = "Gold"
}
