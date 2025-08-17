//
//  Fonts+Rowdies.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/08/25.
//

import SwiftUI

extension Font {
    enum RowdiesWeight: String {
        case regular = "Rowdies-Regular"
        case bold = "Rowdies-Bold"
        case light = "Rowdies-Light"
    }
    
    static func rowdies(_ size: CGFloat, weight: RowdiesWeight = .regular) -> Font {
        .custom(weight.rawValue, size: size)
    }
}

// MARK: Deve ser usada da seguinte forma:
/*
 Text("Regular")
 .font(.rowdies(24))
 
 Text("Bold")
 .font(.rowdies(24, weight: .bold))
 
 Text("Light")
 .font(.rowdies(24, weight: .light))
 }
 */
