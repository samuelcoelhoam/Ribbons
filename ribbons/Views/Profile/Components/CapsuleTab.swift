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
                    Text(section)
                        .font(.archivo(14, weight: .semiBold))
                        .foregroundColor(selectedSection == section ? .accent : .grayLight)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            ZStack {
                                if selectedSection == section {
                                    Capsule()
                                        .fill(Color.gray.opacity(0.1))
                                        .matchedGeometryEffect(id: "sectionCapsule", in: namespace)
                                }
                            }
                        )
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 10)
        .background(
            Capsule()
                .fill(.offWhite.opacity(0.6))
        )
        .overlay(
            Capsule()
                .stroke(Color.white, lineWidth: 1)
        )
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
