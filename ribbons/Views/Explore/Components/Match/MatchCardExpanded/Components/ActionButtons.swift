//
//  ActionButtons.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/10/25.
//

import SwiftUI

struct ActionButtons: View {
    @Binding var navigateToChat: Bool
    @Binding var showExpanded: Bool
    @Binding var match: Match
    var onShare: () -> Void
    
    var body: some View {
        NavigationStack{
            HStack(spacing: 10) {
                
                Button {
                    onShare() 
                } label: {
                    CircleIcon(
                        image: Image(systemName: "square.and.arrow.up"),
                        size: 30,
                        frameSize: 60
                    )
                    .foregroundStyle(.secondaryText)
                }
                
                SliderButton(
                    maxWidth: .infinity,
                    background: .pinkButton.opacity(0.4),
                    borderColor: .white.opacity(0.5),
                    textColor: .white,
                    iconColor: .pinkButton.opacity(0.4),
                    arrowColor: .white,
                    text: "Reply",
                    onEnded: {
                        showExpanded = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            navigateToChat = true
                        }
                    }
                )
            }
        }
    }
}
