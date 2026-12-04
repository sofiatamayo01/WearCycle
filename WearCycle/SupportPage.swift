//
//  SupportPage.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import Foundation

enum SupportPage: String, CaseIterable {
    case howItWorks = "How WearCycle works"
    case pickupSafety = "Pickup safety"
    case sellerGuidelines = "Seller guidelines"
    case faq = "FAQ"
    case about = "About the founders"
    case contact = "Contact us"
    case terms = "Terms"
    case privacy = "Privacy"

    static let websiteAddress = "https://www.wearcycle.co"
    static let contactEmail = "wearcycle29@gmail.com"

    var symbol: String {
        switch self {
        case .howItWorks:
            return "arrow.triangle.2.circlepath"
        case .pickupSafety:
            return "checkmark.shield"
        case .sellerGuidelines:
            return "tag"
        case .faq:
            return "questionmark.circle"
        case .about:
            return "person.2"
        case .contact:
            return "envelope"
        case .terms:
            return "doc.text"
        case .privacy:
            return "lock"
        }
    }

    var opensWebsite: Bool {
        switch self {
        case .about, .terms, .privacy:
            return true
        default:
            return false
        }
    }

    var paragraphs: [String] {
        switch self {
        case .howItWorks:
            return [
                "Browse what BC students are selling or renting on Home, or search and filter by style, size, color, condition, and price.",
                "Tap Message seller to ask questions or make an offer. When you both agree on a price, it's saved in your chat.",
                "Add the item to your Bag and tap Request. The seller accepts and chooses a campus pickup spot and time.",
                "At pickup, show the seller your 4-digit code. They enter it to confirm the handoff. Pay the seller directly with Venmo or cash.",
                "Renting? The seller marks the item returned when you bring it back. Afterward, you can rate the seller."
            ]
        case .pickupSafety:
            return [
                "Meet in a busy, well-lit campus spot during the day, like O'Neill Library or McElroy Commons.",
                "Bring a friend if you like, and tell someone where you're going.",
                "Keep your pickup code private until you're face to face with the seller and have the item in hand.",
                "Look the item over before you pay. If something isn't right, you can walk away.",
                "Never pay before you meet, and never share your BC password or bank details in Messages."
            ]
        case .sellerGuidelines:
            return [
                "Post clear photos of the actual item, and describe any flaws honestly.",
                "Choose the right category, style, size, and condition so buyers can find your item with filters.",
                "Answer messages promptly, and only accept a request when you can make the pickup time.",
                "Mark items sold, or delete them, as soon as they're no longer available.",
                "Only list clothing, accessories, and dorm items that you own."
            ]
        case .faq:
            return [
                "Who can join? Only Boston College students with a verified @bc.edu email.",
                "How do I pay? Directly to the seller at pickup, by Venmo or cash. The app never handles your money.",
                "How does renting work? You pay the rental price for the number of days shown, then return the item to the seller on campus.",
                "Can I change my offer? Yes. Send a new offer in Messages. The newest offer is the one the other person answers.",
                "How do I add my Venmo username? Profile, then Edit profile."
            ]
        case .about:
            return [
                "WearCycle is a student-to-student clothing marketplace built by Boston College students.",
                "Read the founders' story on WearCycle.com."
            ]
        case .contact:
            return [
                "Questions, a problem with an order, or feedback? Email the WearCycle team at \(SupportPage.contactEmail)."
            ]
        case .terms:
            return [
                "WearCycle's terms of use are on WearCycle.com."
            ]
        case .privacy:
            return [
                "WearCycle's privacy policy is on WearCycle.com."
            ]
        }
    }
}
