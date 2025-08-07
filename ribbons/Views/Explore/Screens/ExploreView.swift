//
//  ExploreView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import SwiftUI

struct ExploreView: View {
    var body: some View {
        VStack {
            Text("Hello, World!")
            Text("Top álbuns")
                .padding(.top)

            TopAlbums()
            
            Text("Top artistas")

            TopArtists()
        }
    }
}

#Preview {
    ExploreView()
}
