//
//  ServiceButton.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 14/09/25.
//

import SwiftUI

struct ServiceButton: View {
    let title: String
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.archivo(12, weight: .semiBold))
                .padding(.vertical, 8)
                .padding(.horizontal, 14)
                .frame(minWidth: 80)
        }
        .buttonStyle(PlainButtonStyle())
        .background {
            if isActive {
                Color.primaryText
                    .clipShape(Capsule())
            } else {
                Capsule()
                    .fill(.ultraThickMaterial)
                    .overlay(
                        Capsule().stroke(Color.white, lineWidth: 1)
                    )
            }
        }
        .foregroundColor(isActive ? .white : .primary)
    }
}

#Preview {
    VStack(spacing: 20) {
        ServiceButton(title: "Disconnect", isActive: true) { }
        ServiceButton(title: "Connect", isActive: false) { }
    }
    .padding()
    .background(.black)
}
