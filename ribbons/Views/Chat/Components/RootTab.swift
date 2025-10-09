//
//  RootTab.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 08/10/25.
//

import SwiftUI

struct RootTab: View {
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
                                .padding(.horizontal, -8)
                                .padding(.vertical, 4)
                        }

                        VStack(spacing: 4) {
                            Image(section)
                                .renderingMode(.template)
                                .foregroundColor(selectedSection == section ? Color.primaryText : Color.gray)
                            Text(section)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(selectedSection == section ? Color.primaryText : Color.gray)
                        }
                        .padding(.vertical, 10)
                    }

                }
                .accessibilityLabel("\(section) tab")
                .accessibilityHint(selectedSection == section ? "Currently selected. Double tap to switch to another tab" : "Double tap to select \(section)")
                .accessibilityAddTraits(selectedSection == section ? [.isSelected, .isButton] : .isButton)
            }
            .padding(.horizontal)
        }
        .background(
            Capsule()
                .fill(.offWhite)
        )
        .padding(.vertical, 4)
        .padding(.horizontal, 90)
        .frame(maxHeight: 78)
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
