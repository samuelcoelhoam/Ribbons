//
//  DigitalButton.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 06/09/25.
//

import SwiftUI

struct DigitalButton: View {
    @State var size: CGFloat = 90
    @State private var isPressing: Bool = false
    @State private var timer: Timer?
    @State var maxSize: CGFloat = UIScreen.main.bounds.height * 1.6
    var onFinish: (() -> Void)?
    
    var progress: CGFloat {
        size / maxSize
    }
    
    var circleText: String {
        switch progress {
        case 0..<0.2:
            return "Continue"
        case 0.2..<0.4:
            return "Hold a little longer"
        case 0.4..<0.9:
            return "Almost there"
        default:
            return ""
        }
    }
    
    var body: some View {
        ZStack {
            Circle()
                .fill(.ourWhite.opacity(0.6))
                .frame(width: size + (size/1.5), height: size + (size/1.5))
                .overlay(
                    Text(circleText)
                        .font(.archivo(12, weight: .semiBold))
                        .foregroundColor(.accent)
                        .offset(y: -(size * 0.62))
                )
            

            Circle()
                .fill(.ourWhite)
                .frame(width: size, height: size)
            
            Image(.digital)
                .resizable()
                .scaledToFit()
                .frame(width: 50, height: 50)
        }
        .onLongPressGesture(minimumDuration: 0.1, pressing: { pressing in
            self.isPressing = pressing
            if pressing {
                self.timer = Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { _ in
                    if self.size < self.maxSize {
                        self.size += 2
                    } else {
                        self.timer?.invalidate()
                        self.timer = nil
                        onFinish?()
                    }
                }
            } else {
                self.timer?.invalidate()
                self.timer = nil
                
                withAnimation(.spring()) {
                    self.size = 90
                }
            }
        }, perform: {})
    }
    
    func reachedMaxSize() {
        print("Trigger")
    }
}
