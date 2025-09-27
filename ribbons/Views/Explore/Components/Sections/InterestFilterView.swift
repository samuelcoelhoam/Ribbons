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
                    .foregroundStyle(.terciaryText.opacity(0.4))
                    .padding(.horizontal)
                    .padding(.top)
                
                Spacer()
                
                Button {
                    shouldOpenManualInput = true
                } label: {
                    CircleIcon(image: Image(systemName: "plus"), size: 20, frameSize: 28, background: Color.white)
                        .foregroundStyle(.accent)
                }
                .padding(.top, 12)
                .padding(.trailing, 20)
                
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    Button { selectedCategory = nil } label: {
                        Text("All")
                            .font(.archivo(16, weight: .medium))
                            .foregroundStyle(selectedCategory == nil ? Color.white : Color.gray.opacity(0.9))
                            .padding(.horizontal, 15)
                            .padding(.vertical, 8)
                            .background(
                                Capsule().fill(selectedCategory == nil ? Color.primaryText :  Color.white.opacity(0.1))
                            )
                            .overlay(
                                Capsule().stroke(.offWhite, lineWidth: 1.5)
                            )
                    }

                    ForEach(filters, id: \.self) { media in
                        FilterButton(
                            category: media,
                            isSelected: selectedCategory == media
                        ) {
                            selectedCategory = media
                            exploreViewModel.filter(category: media)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}
