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
            ForEach(sections, id: \.self) { section in
                Button {
                    withAnimation(.spring()) {
                        selectedSection = section
                    }
                } label: {
                    ZStack {
                        if selectedSection == section {
                            Capsule()
                                .fill(Color.gray.opacity(0.1))
                                .matchedGeometryEffect(id: "sectionCapsule", in: namespace)
                                .padding(.horizontal, -4)
                                .padding(.vertical, -2)
                        }

                        Text(section)
                            .font(.archivo(15, weight: .semiBold))
                            .foregroundColor(selectedSection == section ? .accent : .grayLight)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .lineLimit(1)
                    }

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
                .fill(.offWhite.opacity(0.4))
        )
        .overlay(
            Capsule()
                .stroke(Color.white, lineWidth: 1)
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Section selector")
        .accessibilityHint("Swipe left or right to navigate between tabs")
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var selectedSection = "My Interests"
        let sections = ["My Matches", "My Interests"]
        
        var body: some View {
            CapsuleTab(
                selectedSection: $selectedSection,
                sections: sections
            )
        }
    }
    return PreviewWrapper()
}
