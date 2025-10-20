//
//  CircleIcon.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 16/09/25.
//

import SwiftUI

struct CircleIcon: View {
    let image: Image
    let size: CGFloat
    let frameSize: CGFloat
    let background: AnyShapeStyle
    let lineOpacity: CGFloat
    
    init(
        image: Image,
        size: CGFloat = 20,
        frameSize: CGFloat = 36,
        background: (any ShapeStyle)? = nil
    ) {
        self.image = image
        self.size = size
        self.frameSize = frameSize
        
        if let background = background {
            self.background = AnyShapeStyle(background)
            self.lineOpacity = 0
        } else {
            self.background = AnyShapeStyle(Color.ourWhite.opacity(0.3))
            self.lineOpacity = 1
        }
    }

    var body: some View {
        image
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .frame(width: frameSize, height: frameSize)
            .background(Circle().fill(background))
            .overlay(Circle().stroke(.ourWhite.opacity(lineOpacity), lineWidth: 1))
    }
}
