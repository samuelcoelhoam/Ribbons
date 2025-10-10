//
//  TopAlbumsView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//


import SwiftUI
import MusicKit

struct FeedView: View {
    @EnvironmentObject var exploreViewModel: ExploreViewModel

    @Binding var showExpanded: Bool
    @Binding var selectedItem: MediaItem?
    
    var body: some View {
        LazyVStack(spacing: 12) {
            ForEach(exploreViewModel.allMedia, id: \.id) { item in
                MediaCard(item: item)
                { deleted in
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        exploreViewModel.allMedia.removeAll { $0.id == deleted.id }
                    }
                }
                    .padding(.horizontal)
                    .onTapGesture {
                        selectedItem = item
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            showExpanded = true
                        }
                    }
            }
        }
    }
}
