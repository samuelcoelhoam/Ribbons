//
//  TopLikedVideos.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 14/08/25.
//

import Foundation
import SwiftUI

struct TopVideos: View {
    @StateObject var exploreVM = ExploreViewModel()
    
    var body: some View {
        VStack(spacing: 12) {
            ForEach(exploreVM.videos, id: \.id) { video in
                VideoCard(video: video)
                    .padding(.horizontal)
            }
        }
        .task {
            if exploreVM.books.isEmpty {
                exploreVM.loadLikedVideos()
            }
        }
    }
}
