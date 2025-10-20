//
//  GlassBackground.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 26/08/25.
//

import SwiftUI

struct GlassBackground: View {
    let angle: Double
    let brightness: Double
    let refraction: Double
    let depth: Double
    let dispersion: Double
    let frost: Double
    
    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        .ourWhite.opacity(refraction/100 * 0.3),
                        .ourWhite.opacity((refraction/100 * 0.3) * (1 - frost/100))
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .blur(radius: depth * 0.5)
            .brightness(brightness/100 * 0.1)
            .overlay(
                Rectangle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                .ourWhite.opacity(dispersion/100 * 0.2),
                                .clear
                            ]),
                            center: .center,
                            startRadius: 0,
                            endRadius: 50
                        )
                    )
            )
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        .ourWhite.opacity(0.1),
                        .clear
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .rotationEffect(.degrees(angle))
            )
    }
}
    
