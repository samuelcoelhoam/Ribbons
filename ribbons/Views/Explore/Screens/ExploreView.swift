//
//  ExploreView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import SwiftUI

struct ExploreView: View {
    @ObservedObject var exploreViewModel = ExploreViewModel()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Top artistas")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.horizontal)
                
                TopArtists()
                
                Text("Top albums")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.horizontal)
                
                TopAlbums()
                
                Text("Livros")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.horizontal)
                
                TopBooks()
            }
            .padding(.vertical)
        }
    }
}

#Preview {
    ExploreView()
}
