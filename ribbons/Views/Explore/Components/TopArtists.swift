//
//  TopAlbums 2.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 07/08/25.
//

import SwiftUI
import MusicKit

struct TopArtists: View {
    @ObservedObject var exploreViewModel: ExploreViewModel
    

    var body: some View {
        let onlyArtists = exploreViewModel.media.compactMap { $0 as? ArtistData }

        List(onlyArtists, id: \.id) { artist in
            HStack(spacing: 12) {
                AsyncImage(url: URL(string: artist.imageUrl ?? "")) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray
                }
                .frame(width: 60, height: 60)
                .cornerRadius(8)
                
                VStack(alignment: .leading) {
                    Text(artist.name)
                        .font(.headline)
                    Text(artist.genre ?? "Unknown genre")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                Text("\(artist.totalPlays) plays")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }

        .task {
            await exploreViewModel.loadTopArtist()
        }
    }
}
