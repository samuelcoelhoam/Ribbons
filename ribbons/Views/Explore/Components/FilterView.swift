//
//  TopAlbumsView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//


import SwiftUI
import MusicKit

struct FilterView: View {
    @EnvironmentObject var exploreVM : ExploreViewModel
    var category: MediaCategory
    
    var body: some View {
        VStack(spacing: 12) {
            ForEach(exploreVM.media, id: \.id) { item in
                MediaCard(item: item)
                    .padding(.horizontal)
            }
        }
        .task {
            exploreVM.filter(category: category)
        }
    }
}
