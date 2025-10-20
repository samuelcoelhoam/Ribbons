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
                   RoundedRectangle(cornerRadius: 20)
                    .fill(Color.ourWhite.opacity(0.3))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.ourWhite, lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                .frame(width: 70, height: 70)
            
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 50, height: 50)
                .shadow(color: .black.opacity(0.1), radius: 4)
        }
    }
}
