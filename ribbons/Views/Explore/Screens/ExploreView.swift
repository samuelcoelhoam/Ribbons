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
        VStack {
            Text("Top artistas")
                .padding(.top, 40)
            TopArtists()
        }
    }
}

#Preview {
    ExploreView()
}
