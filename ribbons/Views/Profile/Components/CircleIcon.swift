//
//  CircleIcon.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 16/09/25.
//

import SwiftUI

struct CircleIcon: View {
    let systemName: String
    let size: CGFloat
    let frameSize: CGFloat
    let background: AnyShapeStyle
    let lineOpacity: CGFloat
    
    init(systemName: String, size: CGFloat = 20, frameSize: CGFloat = 36, background: (any ShapeStyle)? = nil) {
        self.systemName = systemName
        self.size = size
        self.frameSize = frameSize
        
        
        if let background = background {
            self.background = AnyShapeStyle(background)
            self.lineOpacity = 0
        } else {
            self.background = AnyShapeStyle(Color.white.opacity(0.3))
            self.lineOpacity = 1
        }
    }

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: size, weight: .semibold))
            .frame(width: frameSize, height: frameSize)
            .background(Circle().fill(background))
            .overlay(Circle().stroke(.white.opacity(lineOpacity), lineWidth: 1))
    }
}
