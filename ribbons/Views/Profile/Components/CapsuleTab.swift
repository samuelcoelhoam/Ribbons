//
//  CapsuleTab.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/09/25.
//

import SwiftUI

struct CapsuleTab: View {
    @Binding var selectedSection: String
    @Namespace private var namespace
    let sections: [String]
    
    var body: some View {
        HStack(spacing: 10) {
            ForEach(sections, id: \.self) { (section: String) in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8, blendDuration: 0.2)) {
                        selectedSection = section
                    }
                } label: {
                    CapsuleTabLabel(
                        title: section,
                        isSelected: selectedSection == section,
                        namespace: namespace
                    )
                }
                .accessibilityLabel("\(section) tab")
                .accessibilityHint(selectedSection == section ? "Currently selected. Double tap to switch to another tab" : "Double tap to select \(section)")
                .accessibilityAddTraits(selectedSection == section ? [.isSelected, .isButton] : .isButton)
            }
            .padding(.horizontal)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .padding(.horizontal, 10)
        .background(
            Capsule()
                .fill(Color.offWhite.opacity(0.4))
        )
        .overlay(
            Capsule()
                .stroke(Color.ourWhite, lineWidth: 1)
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Section selector")
        .accessibilityHint("Swipe left or right to navigate between tabs")
    }
}

private struct CapsuleTabLabel: View {
    let title: String
    let isSelected: Bool
    let namespace: Namespace.ID
    
    var body: some View {
        ZStack {
            if isSelected {
                Capsule()
                    .fill(Color.gray.opacity(0.1))
                    .matchedGeometryEffect(id: "sectionCapsule", in: namespace)
                    .padding(.horizontal, -4)
                    .padding(.vertical, -2)
            }
            
            Text(title)
                .font(.archivo(15, weight: .semiBold))
                .foregroundColor(isSelected ? .accent : .grayLight)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .lineLimit(1)
        }
    }
}
