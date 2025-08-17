//
//  FloatingItem.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 16/08/25.
//

struct FloatingItem: Identifiable {
    let id = UUID()
    let imageName: String
    let xRatio: CGFloat // proporção horizontal (0.0 a 1.0)
    let yRatio: CGFloat // proporção vertical (0.0 a 1.0)
    let delay: Double
}
