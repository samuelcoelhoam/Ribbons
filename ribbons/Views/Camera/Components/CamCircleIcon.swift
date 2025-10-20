//
//  CamCircleIcons.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 14/10/25.
//

import SwiftUI

struct CamCircleIcon: View {
    var isFlash: Bool = false
    let image: Image
    let size: CGFloat
    let frameSize: CGFloat

    init(
    image: Image,
    isFlash: Bool = false,
    size: CGFloat,
    frameSize: CGFloat
    ) {
        self.image = image
        self.isFlash = isFlash
        self.size = size
        self.frameSize = frameSize
    }
    
    var body: some View {
        ZStack {
            Circle()
                .foregroundStyle(isFlash ? Color.yellow.opacity(0.3) : Color.ourWhite.opacity(0.3))
                .frame(width: frameSize, height: frameSize)
            CircleIcon(image: image, size: size, frameSize: frameSize)
        }
    }
}
