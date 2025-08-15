//
//  ExploreView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import SwiftUI

struct ExploreView: View {
    @StateObject var exploreViewModel = ExploreViewModel()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
//                Text("Top artistas")
//                    .font(.headline)
//                    .frame(maxWidth: .infinity, alignment: .center)
//                    .padding(.horizontal)
//                
//                TopArtists(exploreViewModel: exploreViewModel)
//                
//                Text("Top albums")
//                    .font(.headline)
//                    .frame(maxWidth: .infinity, alignment: .center)
//                    .padding(.horizontal)
//                
//                TopAlbums(exploreViewModel: exploreViewModel)
//                
//                Text("Livros")
//                    .font(.headline)
//                    .frame(maxWidth: .infinity, alignment: .center)
//                    .padding(.horizontal)
//                
//                TopBooks()
//                
//                Text("Canais do Youtube")
//                    .font(.headline)
//                    .frame(maxWidth: .infinity, alignment: .center)
//                    .padding(.horizontal)
//                
//                TopChannels()
//                
//                Text("Videos")
//                    .font(.headline)
//                    .frame(maxWidth: .infinity, alignment: .center)
//                    .padding(.horizontal)
//                
//                TopVideos()
                
                FeedView()
                
            }
            .padding(.vertical)
            .task {
                await exploreViewModel.loadTopAlbums()
            }
        }
    }
}

#Preview {
    ExploreView()
}
