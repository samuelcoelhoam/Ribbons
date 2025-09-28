//
//  DiscoView.swift
//  kanban
//
//  Created by Jessica Rodrigues on 26/08/25.
//

import SwiftUI

struct DiscoView: View {
    let name: String
    let size: CGFloat
    
    @State private var rotationAngle: Double = 0
    
    var body: some View {
        ZStack {
            Image(.disco)
                .resizable()
                .frame(width: size, height: size)
            
            Image(name)
                .resizable()
                .frame(width: size * 0.4, height: size * 0.4)
                .clipShape(Circle())
        }
        .rotationEffect(.degrees(rotationAngle))
        .onAppear {
            withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                rotationAngle = 360
            }
        }
    }
}
