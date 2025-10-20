//
//  ActionButtons.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/10/25.
//

import SwiftUI

struct ActionButtons: View {
    @Binding var match: Match
    var onReply: () -> Void
    var onShare: () -> Void
    
    var body: some View {
        HStack(spacing: 10) {
            // Botão de compartilhar
            Button(action: onShare) {
                CircleIcon(
                    image: Image(systemName: "square.and.arrow.up"),
                    size: 30,
                    frameSize: 60
                )
                .foregroundStyle(.secondaryText)
            }
            
            // Botão principal "Reply" com slider
            SliderButton(
                maxWidth: .infinity,
                background: .pinkButton.opacity(0.4),
                borderColor: .newWhite.opacity(0.5),
                textColor: .newWhite,
                iconColor: .pinkButton.opacity(0.4),
                arrowColor: .newWhite,
                text: "Reply",
                onEnded: {
                    onReply()
                }
            )
        }
    }
}
