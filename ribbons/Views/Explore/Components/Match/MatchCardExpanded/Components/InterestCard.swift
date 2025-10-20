//
//  InterestCard.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/10/25.
//

import SwiftUI

struct InterestCard: View {
    let interest: (any MediaItem)?
    
    var body: some View {
        VStack(spacing: 20) {
            if let interest = interest, let name = interest.displayName {
                CoverView(size: 150, item: interest)
                
                Text(name)
                    .font(.archivo(20, weight: .bold))
                    .foregroundStyle(.accent)
            }
        }
        .padding(35)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ourWhite.opacity(0.4))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(.ourWhite, lineWidth: 1)
        )
    }
}
