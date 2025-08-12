//
//  ExploreView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import SwiftUI

struct ExploreView: View {
    
    @StateObject private var exploreViewModel = ExploreViewModel()
    
    var body: some View {
        VStack {
            Text("Top artistas")
                .padding(.top, 40)
            TopArtists(exploreViewModel: exploreViewModel)
                .padding(.top, 40)
            
            Text("Top albums")
                .padding(.top, 40)
            TopAlbums(exploreViewModel: exploreViewModel)
        }
    }
}

#Preview {
    ExploreView()
}
