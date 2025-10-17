//
//  InterestStats.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/10/25.
//

import SwiftUI

struct InterestStats: View {
    let interest: (any MediaItem)?
    @Binding var showStars: Bool
    @Binding var showPlays: Bool
    
    var body: some View {
        VStack(spacing: 3) {
            if showStars {
                if interest?.rate != nil {
                    HStack(spacing: 2) {
                        ForEach(0..<max(interest?.rate ?? 0, 0), id: \.self) { _ in
                            Text("⭐️")
                                .font(.system(size: 12))
                                .transition(.opacity.combined(with: .scale))
                        }
                    }
<<<<<<< HEAD
                    .padding()
=======
>>>>>>> develop
                } else {
                    Image(systemName: "star.slash")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondaryText)
                        .transition(.opacity.combined(with: .scale))
                        .padding()
                }
            }
            
            if showPlays {
                Text("\(interest?.playCount ?? 1) plays")
                    .foregroundStyle(.secondaryText)
                    .font(.archivo(12, weight: .regular))
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.white.opacity(0.3))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(.white, lineWidth: 1)
                    )
                    .transition(.opacity.combined(with: .scale))
            }
        }
    }
}

