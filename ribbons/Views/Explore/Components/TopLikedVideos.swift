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
        let onlyVideos = exploreVM.media.compactMap { $0 as? Video }
        VStack(spacing: 12) {
            ForEach(onlyVideos, id: \.id) { video in
                VideoCard(video: video)
                    .padding(.horizontal)
            }
        }
        .task {
            exploreVM.loadLikedVideos()
        }
    }
}
