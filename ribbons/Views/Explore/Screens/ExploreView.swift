//
//  ExploreView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import SwiftUI

struct ExploreView: View {
    @StateObject var exploreViewModel = ExploreViewModel()
    @State private var selectedCategory: MediaCategory? = nil
    
    var body: some View {
        VStack {
            ScrollView(.horizontal) {
                HStack(spacing: 20) {
                    ForEach(MediaCategory.allCases) { media in
                        Button {
                            if selectedCategory == media {
                                selectedCategory = nil
                                exploreViewModel.media.removeAll()
                            } else {
                                selectedCategory = media
                                exploreViewModel.filter(category: media)
                            }
                        } label: {
                            Text(media.label)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(selectedCategory == media ? Color.blue : Color.gray.opacity(0.2))
                                )
                                .foregroundColor(selectedCategory == media ? .white : .primary)
                        }
                    }
                }
            }
            
            ScrollView {
                if let category = selectedCategory {
                    FilterView(exploreVM: exploreViewModel, category: category)
                } else {
                    FeedView(exploreVM: exploreViewModel)
                }
            }
            .padding(.vertical)
            .task {
                await exploreViewModel.loadTopAlbums()
            }
        }
    }
}
