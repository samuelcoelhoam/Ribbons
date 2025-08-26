//
//  PlatformIconView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 26/08/25.
//

import SwiftUI


struct PlatformIconView: View {
    let imageName: String
    
    var body: some View {
        ZStack {
            // Container principal com glassmorphism
            RoundedRectangle(cornerRadius: 30)
                .fill(.clear)
                .background(
                    GlassBackground(
                        angle: 180,
                        brightness: 100,
                        refraction: 94,
                        depth: 8,
                        dispersion: 31,
                        frost: 20
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 30))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 30)
                        .stroke(.white.opacity(0.3), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                .frame(width: 80, height: 80)
            
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 50, height: 50)
                .shadow(color: .black.opacity(0.1), radius: 4)
        }
    }
}
