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
        let style: TextStyle
        
        switch size {
        case 34:
            style = .largeTitle // Mapeia para largeTitle
        case 26:
            style = .title // Mapeia para title
        case 24:
            style = .title2 // Mapeia para title2
        case 22:
            style = .title3 // Mapeia para title3 (Usando o title3 como proxy para H4)
        case 20:
            style = .headline // Mapeia para headline (Usando headline como proxy para H5)
        case 18:
            style = .subheadline // Mapeia para subheadline (Usando subheadline como proxy para H6)
        case 16:
            style = .body // Mapeia para body
        case 14:
            style = .caption // Mapeia para caption
        case 12:
            style = .footnote // Mapeia para footnote (Usando footnote como proxy para o seu 'regular' menor)
        default:
            // Para qualquer outro tamanho, usa .body como fallback
            style = .body
        }
        
        // Retorna a fonte customizada, usando o TextStyle mapeado como referência para o Dynamic Type
        return .custom(weight.rawValue, size: size, relativeTo: style)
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
