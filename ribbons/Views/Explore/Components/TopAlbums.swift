//
//  TopAlbumsView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//


import SwiftUI
import MusicKit

struct TopAlbums: View {
    @StateObject private var viewModel = ExploreViewModel()
    
    var body: some View {
        List(viewModel.topAlbums, id: \.album.id) { item in
            HStack(spacing: 12) {
                AsyncImage(url: item.album.artwork?.url(width: 200, height: 200)) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray
                }
            
                .frame(width: 60, height: 60)
                .cornerRadius(8)
                
                VStack(alignment: .leading) {
                    Text(item.album.title)
                        .font(.headline)
                    Text(item.album.artistName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                Text("\(item.totalPlays) plays")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

        }
        .task {
            await viewModel.loadTopAlbumsFromAppleMusic()
        }
    }
}
