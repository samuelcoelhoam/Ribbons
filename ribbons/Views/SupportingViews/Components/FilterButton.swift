//
//  FilterButton.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 20/09/25.
//

import SwiftUI

struct FilterButton: View {
    let category: MediaCategory
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Text(category.label)
                .font(.archivo(16, weight: .medium))
                .foregroundStyle(isSelected ? Color.white : Color.gray.opacity(0.9))
                .padding(.horizontal, 8)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.primaryText : Color.white.opacity(0.3))
                )
                .overlay(
                    Capsule().stroke(isSelected ? Color.clear : Color.white, lineWidth: 1)
                )
        }
    }
}
