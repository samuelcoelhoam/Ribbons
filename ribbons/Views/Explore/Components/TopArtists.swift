//
//  TopAlbums 2.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 07/08/25.
//

import SwiftUI
import MusicKit

struct TopArtists: View {
    @StateObject private var viewModel = ExploreViewModel()
    
    var body: some View {
        List(viewModel.topArtists, id: \.artist.id) { item in
            HStack(spacing: 12) {
                AsyncImage(url: item.artist.artwork?.url(width: 200, height: 200)) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray
                }
            
                .frame(width: 60, height: 60)
                .cornerRadius(8)
                
                VStack(alignment: .leading) {
                    Text(item.artist.name)
                        .font(.headline)
                    Text(item.artist.name)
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
            await viewModel.loadTopArtists()
        }
    }
}
