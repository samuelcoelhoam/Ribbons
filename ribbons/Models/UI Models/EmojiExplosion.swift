//
//  EmojiExplosion.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 26/09/25.
//

import Foundation


struct EmojiExplosion: Identifiable {
    let id = UUID()
    let emoji: String
    let origin: CGPoint
    var offset: CGSize = .zero
    var opacity: Double = 1
}
