//
//  FloatingImage.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 16/08/25.
//

import SwiftUI


struct FloatingImage: View {
    
    let item: FloatingItem
    
    @State private var isVisible = false
    @State private var floatUp = false
    
    private func imageSize(for geo: GeometryProxy) -> CGSize {
        let name = item.imageName.lowercased()
        let baseWidth = geo.size.width
        let baseHeight = geo.size.height
        
        if name.contains("book") {
            return CGSize(width: baseWidth * (65/340), height: baseHeight * (94/794))
        } else if name.contains("disco") {
            return CGSize(width: baseWidth * (100/340), height: baseWidth * (100/340))
        } else if name.contains("game") {
            return CGSize(width: baseWidth * (70/340), height: baseWidth * (70/340))
        } else {
            return CGSize(width: baseWidth * (70/340), height: baseWidth * (70/340))
        }
    }
    
    var body: some View {
        GeometryReader { geo in
            let size = imageSize(for: geo)
            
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
}
