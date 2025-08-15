//
//  TopAlbumsView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//


import SwiftUI
import MusicKit

struct TopAlbums: View {
    @ObservedObject var exploreViewModel: ExploreViewModel
    
    var body: some View {
        let onlyAlbums = exploreViewModel.media.compactMap { $0 as? AlbumData }
        
        List(onlyAlbums, id: \.id) { item in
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
                    Text(item.artist ?? "Unknown")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                Text("\(item.totalPlays) plays")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

        }
        
        .onAppear {
                print(exploreViewModel.topAlbums)
            
        }
    }
}
