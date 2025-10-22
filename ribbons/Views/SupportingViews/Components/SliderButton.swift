//
//  SliderButton.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 21/09/25.
//

import SwiftUI

struct SliderButton: View {
    var maxWidth: CGFloat? = nil

    // MARK: - Custom Colors
    var background: Color? = nil
    var borderColor: Color = .newWhite
    var textColor: Color = .primaryText
    var iconColor: Color = .primaryText
    var arrowColor: Color = .newWhite
    
    // MARK: - State
    @State private var offset: CGFloat = .zero
    @State private var widthOfSlide: CGFloat = .zero
    @State private var userDragging: Bool = false
    
    var text: String
    var onEnded: (() -> Void)? = nil

    // MARK: - Gesture
    private var drag: some Gesture {
        DragGesture()
            .onChanged { value in
                withAnimation(.easeOut) {
                    offset = min(max(0, value.translation.width - 10), widthOfSlide)
                    userDragging = true
                }
            }
            .onEnded { value in
                withAnimation(.spring()) {
                    userDragging = false
                    if value.translation.width >= (widthOfSlide * 0.7) {
                        offset = widthOfSlide - 10
                        onEnded?()
                    } else {
                        offset = .zero
                    }
                }
            }
    }

    // MARK: - Body
    var body: some View {
        VStack {
            ZStack(alignment: .center) {
                // Fundo
                RoundedRectangle(cornerRadius: 25)
                    .fill(background ?? .ourWhite.opacity(0.4))
                    .frame(height: 55)
                    .overlay(
                        RoundedRectangle(cornerRadius: 25)
                            .stroke(borderColor, lineWidth: 1)
                    )

                // Texto
                Text(text)
                    .font(.archivo(16, weight: .semiBold))
                    .foregroundStyle(textColor)
                    .opacity(userDragging ? 0 : 1)

                // Arrows
                HStack {
                    Spacer()
                    PulsingArrows(color: arrowColor)
                        .padding(.trailing, 20)
                        .opacity(userDragging ? 0 : 1)
                }

                // Botão deslizante
                HStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.newWhite)
                            .frame(width: 60, height: 60)
                        Image(systemName: "chevron.right")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 25, height: 20)
                            .foregroundStyle(iconColor)
                    }
                    .offset(x: offset)
                    .gesture(drag)
                    Spacer()
                }
            }
            .frame(maxWidth: maxWidth ?? .infinity, maxHeight: 55)
            .background(
                GeometryReader { geometry in
                    Color.clear
                        .onAppear {
                            widthOfSlide = geometry.size.width - 50
                        }
                }
            )
        }
    }

}

// MARK: - PulsingArrows
struct PulsingArrows: View {
    @State private var animate = false
    var color: Color = .ourWhite
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<3) { i in
                Image(systemName: "chevron.right")
                    .resizable()
                    .frame(width: 10, height: 16)
                    .foregroundStyle(color)
                    .opacity(animate ? 0 : 1)
                    .animation(
                        Animation
                            .easeInOut(duration: 0.6)
                            .repeatForever()
                            .delay(Double(i) * 0.2),
                        value: animate
                    )
            }
        }
        .onAppear {
            animate = true
        }
    }
}
