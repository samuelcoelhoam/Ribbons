//
//  InterestFilterView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/09/25.
//

import SwiftUI

struct InterestFilterView: View {
    @Binding var selectedCategory: MediaCategory?
    @EnvironmentObject var exploreViewModel: ExploreViewModel

    var filters: [MediaCategory]

    var body: some View {
        VStack(alignment: .leading) {
            Text("Interest")
                .font(.archivo(24, weight: .bold))
                .foregroundStyle(.terciaryText.opacity(0.4))
                .padding(.horizontal)
                .padding(.top)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    Button { selectedCategory = nil } label: {
                        Text("All")
                            .font(.archivo(16, weight: .medium))
                            .foregroundStyle(selectedCategory == nil ? Color.white : Color.gray.opacity(0.9))
                            .padding(.horizontal, 15)
                            .padding(.vertical, 8)
                            .background(
                                Capsule().fill(selectedCategory == nil ? Color.primaryText :  Color.white.opacity(0.1))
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
