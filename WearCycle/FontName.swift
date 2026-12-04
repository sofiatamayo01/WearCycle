//
//  FontName.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI

enum FontName: String {
    case baskerville = "LibreBaskerville-Regular"
    case baskervilleBold = "LibreBaskerville-Bold"
    case baskervilleItalic = "LibreBaskerville-Italic"
    case bodoniBold = "BodoniModa28pt-Bold"
    case kalam = "Kalam-Regular"

    func size(_ points: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        return Font.custom(rawValue, size: points, relativeTo: style)
    }
}
