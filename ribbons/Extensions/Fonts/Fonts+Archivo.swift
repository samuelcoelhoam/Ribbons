//
//  Fonts+Rowdies.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/08/25.
//

import SwiftUI

extension Font {
    enum ArchivoWeight: String {
        case regular = "Archivo-Regular"
        case bold = "Archivo-Bold"
        case semiBold = "Archivo-SemiBold"
        case medium = "Archivo-Medium"
    }
    
    static func archivo(_ size: CGFloat, weight: ArchivoWeight = .regular) -> Font {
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
