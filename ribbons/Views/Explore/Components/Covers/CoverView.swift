//
//  CoverView.swift
//  kanban
//
//  Created by Jessica Rodrigues on 07/09/25.
//

import SwiftUI

struct CoverView: View {
    var size: CGFloat
    var item: DisplayableItem
    @State var expanded: Bool = false
    
    var body: some View {
        ZStack {
            switch item.category {
            case .book:
                BookCoverView(size: size, imageURL: item.imageURL)
                    .padding(.horizontal)
            case .album:
                AlbumCoverView(size: size, imageURL: item.imageURL)
                    .padding(.horizontal)
            case .artist:
                ArtistCoverView(size: size, imageURL: item.imageURL)
                    .padding(.horizontal)
            case .track, .video, .channel, .game:
                DefaultCoverView(size: size, imageURL: item.imageURL, service: item.category, expanded: expanded)
                    .padding(.horizontal)
            }
            
        }
    }
}
