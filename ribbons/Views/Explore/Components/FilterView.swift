//
//  TopAlbumsView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//


import SwiftUI
import MusicKit

struct FilterView: View {
    @EnvironmentObject var exploreVM: ExploreViewModel
    var category: MediaCategory
    
    @Binding var showExpanded: Bool
    @Binding var selectedItem: MediaItem?
    
    var body: some View {
        ZStack {
            if exploreVM.media.isEmpty {
                ContentUnavailableView {
                    Label {
                        Text(category.emptyTitle)
                            .font(.archivo(15, weight: .medium))
                            .foregroundColor(.secondaryText)
                    } icon: {
                        Image(systemName: category.emptyIcon)
                            .foregroundColor(.secondaryText)
                    }
                } description: {
                    Text(category.emptyDescription)
                        .foregroundColor(.secondaryText.opacity(0.8))
                }
                .padding()
            } else {
                VStack(spacing: 12) {
                    ForEach(exploreVM.media, id: \.id) { item in
                        MediaCard(item: item)
                        { deleted in
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                exploreVM.media.removeAll { $0.id == deleted.id }
                            }
                        }
                            .padding(.horizontal, 20)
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
        .task {
            exploreVM.filter(category: category)
        }
    }
}
