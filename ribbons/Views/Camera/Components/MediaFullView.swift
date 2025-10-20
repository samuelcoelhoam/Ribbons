//
//  MediaFullView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 17/09/25.
//

import SwiftUI
import AVKit

struct MediaFullView: View {
    var media: PreviewMedia
    
    var body: some View {
        Group {
            if let image = media.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            } else if let player = media.player {
                VideoPlayer(player: player)
                    .ignoresSafeArea()
                    .onAppear {
                        player.seek(to: .zero)
                        player.play()
                    }
                    .onDisappear {
                        player.pause()
                    }
            } else {
                Color.black.ignoresSafeArea()
                ProgressView()
                    .tint(.ourWhite)
            }
        }
    }
}
