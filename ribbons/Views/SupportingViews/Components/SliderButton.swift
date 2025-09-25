//
//  SliderButton.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 21/09/25.
//

import SwiftUI

struct SliderButton: View {
    var height: CGFloat = 70
    var maxWidth: CGFloat? = nil
    
    @State var offset: CGFloat = .zero
    @State var widthOfSlide: CGFloat = .zero
    @State var userDragging: Bool = false
    var text: String
    
    var onEnded: (() -> Void)? = nil

    var drag: some Gesture {
        DragGesture()
            .onChanged { value in
                withAnimation {
                    offset = max(0, value.translation.width)
                    userDragging = true
                }
            }
            .onEnded { value in
                withAnimation {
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

    var body: some View {
        GeometryReader { geometry in
            VStack {
                Spacer()
                ZStack(alignment: .center) {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.thinMaterial)
                        .frame(height: 60)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white, lineWidth: 1)
                        )
                        .clipShape(Capsule())

                    Text(text)
                        .font(.archivo(16, weight: .semiBold))
                        .opacity(userDragging ? 0 : 1)
                        .foregroundStyle(.primaryText)
                        .fontWeight(.bold)
                        .font(.title3)

                    HStack {
                        Spacer()
                        PulsingArrows()
                            .padding(.trailing, 20)
                            .opacity(userDragging ? 0 : 1)
                    }

                    HStack {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white)
                                .frame(width: 50, height: 50)

                            Image(systemName: "chevron.right")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 25, height: 25)
                                .foregroundStyle(.primaryText)
                        }
                        .offset(x: offset)
                        .gesture(drag)

                        Spacer()
                    }
                }
                .frame(maxWidth: maxWidth ?? .infinity)
                .frame(height: height)
                .scaleEffect(userDragging ? 0.99 : 1.0)
                .onTapGesture {
                    withAnimation {
                        userDragging = true
                        offset = 20
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                        withAnimation {
                            userDragging = false
                            offset = .zero
                        }
                    }
                }

                .onAppear {
                    widthOfSlide = geometry.size.width - 50 - 10
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding()
    }
}

struct PulsingArrows: View {
    @State private var animate = false
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<3) { i in
                Image(systemName: "chevron.right")
                    .resizable()
                    .frame(width: 10, height: 16)
                    .foregroundStyle(.white)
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
