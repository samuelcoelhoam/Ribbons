//
//  FloatingImage.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 16/08/25.
//

import SwiftUI


struct FloatingImage: View {
    @ObservedObject var styleViewModel: AuthStyleViewModel
    
    @State private var isVisible = false
    @State private var floatUp = false
    
    let item: FloatingItem
    let geo: GeometryProxy
    var size: CGSize
    
    var body: some View {
        
        Image(item.imageName)
            .resizable()
            .frame(width: size.width, height: size.height)
            .position(
                x: geo.size.width * item.xRatio,
                y: geo.size.height * item.yRatio
            )
            .opacity(isVisible ? 1 : 0)
            .scaleEffect(isVisible ? 1 : 0.8)
            .offset(y: floatUp ? -5 : 5)
        
            .onAppear {
                // Delay da entrada
                DispatchQueue.main.asyncAfter(deadline: .now() + item.delay) {
                    withAnimation(.easeOut(duration: 0.5)) {
                        isVisible = true
                    }
                    
                    // Animação de flutuação infinita
                    withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                        floatUp.toggle()
                    }
                }
            }
        
    }
}
