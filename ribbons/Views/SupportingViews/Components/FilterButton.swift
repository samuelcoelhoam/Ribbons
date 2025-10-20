//
//  FilterButton.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 20/09/25.
//

import SwiftUI

struct FilterButton: View {
    let label: String
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Text(label)
                .font(.archivo(16, weight: .medium))
                .foregroundStyle(isSelected ? Color.ourWhite : Color.gray.opacity(0.9))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.primaryText : Color.ourWhite.opacity(0.3))
                )
                .overlay(
                    Capsule().stroke(isSelected ? Color.clear : Color.ourWhite, lineWidth: 1)
                )
        }
    }
}
