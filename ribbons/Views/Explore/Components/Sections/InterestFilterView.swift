//
//  InterestFilterView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/09/25.
//

import SwiftUI

struct InterestFilterView: View {
    @Binding var shouldOpenManualInput: Bool
    @Binding var selectedCategory: MediaCategory?
    @EnvironmentObject var exploreViewModel: ExploreViewModel

    var filters: [MediaCategory]

    var body: some View {
        VStack(alignment: .leading) {
            HStack(alignment: .bottom) {
                Text("Interest")
                    .font(.archivo(24, weight: .bold))
                    .foregroundStyle(.titleText)
                    .padding(.horizontal)
                    .padding(.top)
                    .accessibilityAddTraits(.isHeader)
                
                Spacer()
                
                Button {
                    shouldOpenManualInput = true
                } label: {
                    CircleIcon(image: Image(systemName: "plus"),
                               size: 16,
                               frameSize: 28,
                               background: Color.ourWhite)
                        .foregroundStyle(.accent)
                        .fontWeight(.bold)
                }
                .padding(.top, 12)
                .padding(.trailing, 20)
                .accessibilityLabel("Add interest")
                .accessibilityHint("Tap here to add new interests.")
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    
                    Button { selectedCategory = nil } label: {
                        Text("All")
                            .font(.archivo(16, weight: .medium))
                            .foregroundStyle(selectedCategory == nil ? Color.ourWhite : Color.gray.opacity(0.9))
                            .padding(.horizontal, 15)
                            .padding(.vertical, 8)
                            .background(
                                Capsule().fill(selectedCategory == nil ? Color.primaryText :  Color.ourWhite.opacity(0.3))
                            )
                            .overlay(
                                Capsule().stroke(.offWhite, lineWidth: 1.5)
                            )
                    }
                    .accessibilityLabel("All interests")
                    .accessibilityAddTraits(selectedCategory == nil ? .isSelected : [])
                    
                    ForEach(filters, id: \.self) { media in
                        FilterButton(
                            label: media.label,
                            isSelected: selectedCategory == media
                        ) {
                            selectedCategory = media
                            exploreViewModel.filter(category: media)
                        }
                        .accessibilityLabel(media.label)
                        .accessibilityAddTraits(selectedCategory == media ? .isSelected : [])
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}
