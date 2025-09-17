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
        HStack(spacing: 15) {
            ForEach(sections, id: \.self) { section in
                Button {
                    withAnimation(.spring()) {
                        selectedSection = section
                    }
                } label: {
                    Text(section)
                        .font(.archivo(14, weight: .semiBold))
                        .foregroundColor(selectedSection == section ? .accent : .grayLight)
                        .padding(.horizontal, 15)
                        .padding(.vertical, 6)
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
        .padding(.vertical, 5)
        .padding(.horizontal, 10)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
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
                sections: sections // 🔹 passado de fora
            )
        }
    }
    return PreviewWrapper()
}
