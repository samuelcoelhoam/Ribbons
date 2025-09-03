//
//  TopAlbumsView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//


import SwiftUI
import MusicKit

struct FeedView: View {
    @EnvironmentObject var exploreVM : ExploreViewModel
    
    var body: some View {
        LazyVStack(spacing: 12) {
            ForEach(exploreVM.allMedia, id: \.id) { item in
                MediaCard(item: item)
                    .padding(.horizontal)
            }
        }
    }
}
