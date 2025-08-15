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
        List(exploreViewModel.topArtists, id: \.id) { item in
            HStack(spacing: 12) {
                AsyncImage(url: URL(string: item.imageUrl ?? "0000")) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color.gray
                }
            
                .frame(width: 60, height: 60)
                .cornerRadius(8)
                
                VStack(alignment: .leading) {
                    Text(item.name)
                        .font(.headline)
                    Text(item.name)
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
            await exploreViewModel.loadTopArtist()
        }
    }
}
