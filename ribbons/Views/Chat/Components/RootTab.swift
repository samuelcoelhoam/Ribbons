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
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        selectedSection = section
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(section)
                            .renderingMode(.template)
                            .foregroundColor(selectedSection == section ? Color.primaryText : Color.gray)
                            .frame(width: 22, height: 22)
                        
                        Text(section)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(selectedSection == section ? Color.primaryText : Color.gray)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        ZStack {
                            if selectedSection == section {
                                Capsule()
                                    .foregroundStyle(Color.tabBarControl.opacity(0.1))
                                    .matchedGeometryEffect(id: "sectionCapsule", in: namespace)
                                    .padding(.horizontal, -6)
                                    .padding(.vertical, -2) // ligeiramente menor que a branca
                            }
                        }
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(section) tab")
                .accessibilityHint(selectedSection == section
                    ? "Currently selected. Double tap to switch to another tab"
                    : "Double tap to select \(section)"
                )
                .accessibilityAddTraits(selectedSection == section ? [.isSelected, .isButton] : .isButton)
            }
        }
        .padding(.horizontal)
        
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(Color.offWhite)
        )
        .padding(.horizontal, 90)
        .frame(maxHeight: 88)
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
            RootTab(selectedSection: $selectedSection, sections: sections)
        }
    }
    return PreviewWrapper()
}
