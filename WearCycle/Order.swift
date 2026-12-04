//
//  Order.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import Foundation
import MapKit
import FirebaseFirestore

enum PickupSpot: String, Codable, CaseIterable {
    case oNeillLibrary = "O'Neill Library"
    case gassonQuad = "Gasson Quad"
    case mcElroyCommons = "McElroy Commons"
    case corcoranCommons = "Corcoran Commons"
    case stokesHall = "Stokes Hall"
    case recCenter = "Margot Connell Recreation Center"

    var coordinate: CLLocationCoordinate2D {
        switch self {
        case .oNeillLibrary:
            return CLLocationCoordinate2D(latitude: 42.3361, longitude: -71.1691)
        case .gassonQuad:
            return CLLocationCoordinate2D(latitude: 42.3356, longitude: -71.1700)
        case .mcElroyCommons:
            return CLLocationCoordinate2D(latitude: 42.3370, longitude: -71.1712)
        case .corcoranCommons:
            return CLLocationCoordinate2D(latitude: 42.3389, longitude: -71.1660)
        case .stokesHall:
            return CLLocationCoordinate2D(latitude: 42.3349, longitude: -71.1712)
        case .recCenter:
            return CLLocationCoordinate2D(latitude: 42.3375, longitude: -71.1670)
        }
    }
}

enum OrderKind: String, Codable, CaseIterable {
    case buy = "Buy"
    case rent = "Rent"
}

enum OrderStatus: String, Codable {
    case requested, accepted, declined, cancelled, pickedUp, returned

    var label: String {
        switch self {
        case .requested:
            return "Waiting for seller"
        case .accepted:
            return "Accepted · ready for pickup"
        case .declined:
            return "Declined by seller"
        case .cancelled:
            return "Cancelled"
        case .pickedUp:
            return "Picked up"
        case .returned:
            return "Returned"
        }
    }
}

struct Order: Codable, Identifiable {
    @DocumentID var id: String?
    var listingID = ""
    var listingTitle = ""
    var listingImageURL = ""
    var buyerUID = ""
    var buyerName = ""
    var sellerUID = ""
    var sellerName = ""
    var kind = OrderKind.buy
    var price = 0.0
    var rentDays = 0
    var status = OrderStatus.requested
    var pickupCode = ""
    var pickupSpot: PickupSpot?
    var pickupDate: Date?
    var createdAt = Date()

    var priceText: String {
        if kind == .buy {
            return "Buy · \(price.formatted(.currency(code: "USD")))"
        } else {
            return "Rent · \(price.formatted(.currency(code: "USD"))) for \(rentDays) days"
        }
    }
}

extension Order {
    static var preview: Order {
        var order = Order()
        order.listingTitle = "Free People Babydoll Cami"
        order.sellerName = "Lauren Craven"
        order.price = 22
        return order
    }
}
