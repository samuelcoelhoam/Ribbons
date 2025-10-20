//
//  VideoTimer.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/10/25.
//

import SwiftUI

struct VideoTimer: View {
    let background = AnyShapeStyle(Color.black.opacity(0.2))
    let duration: TimeInterval
       
       private var formattedDuration: String {
           let minutes = Int(duration) / 60
           let seconds = Int(duration) % 60
           return String(format: "%02d:%02d", minutes, seconds)
       }
    
    var body: some View {
        ZStack {
            Text(formattedDuration)
                .font(.archivo(18, weight: .semiBold))
                .foregroundStyle(.ourWhite)
                .padding(14)
                .accessibilityLabel("Timer Count")
                .accessibilityHint("Here you can find the actual duration of your video")
        }
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .foregroundStyle(Color.cyanCam.opacity(0.8))
                RoundedRectangle(cornerRadius: 24)
                    .foregroundStyle(background)
                    .overlay(RoundedRectangle(cornerRadius: 24).stroke(.ourWhite.opacity(1), lineWidth: 1))
            }
        }
    }
}

