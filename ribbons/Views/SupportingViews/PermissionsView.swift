//
//  PermissionsView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 08/08/25.
//

import SwiftUI

struct PermissionsView: View {
    @StateObject private var musicViewModel = MusicViewModel()
    @StateObject private var gameViewModel = GameViewModel()
    @StateObject var bookViewModel = HardcoverAPIViewModel()
    @StateObject var youtubeViewModel = YoutubeViewModel()
    @StateObject var exploreViewModel = ExploreViewModel()
    
    var body: some View {
        Group {
            if musicViewModel.isMusicAuthorized == .undefined {
                MusicView(musicViewModel: musicViewModel)
                    .transition(.move(edge: .trailing))
            } else if gameViewModel.isGameAuthorized == .undefined {
                GameView(gameViewModel: gameViewModel)
                    .transition(.move(edge: .trailing))
            }
            else if bookViewModel.isBookAuthorized == .undefined {
                BookPermissionView(bookViewModel: bookViewModel)
                    .transition(.move(edge: .trailing))
            }
            else if youtubeViewModel.isVideoAuthorized == .undefined {
                YoutubePermissionView(videoViewModel: youtubeViewModel)
                    .transition(.move(edge: .trailing))
            } else if exploreViewModel.isLoading {
                SuccessfulConnectionView(
                    exploreViewModel: exploreViewModel
                )
            }
            else {
                ExploreView(exploreViewModel: exploreViewModel)
                    .transition(.move(edge: .trailing))
            }
        }
        .animation(
            .easeInOut,
            value: (
                musicViewModel.isMusicAuthorized != .undefined ||
                gameViewModel.isGameAuthorized != .undefined ||
                bookViewModel.isBookAuthorized != .undefined ||
                youtubeViewModel.isVideoAuthorized != .undefined
            )
        )
        .onReceive(NotificationCenter.default.publisher(for: .spotifyCallback)) { notification in
            if let url = notification.object as? URL {
                musicViewModel.handleCallbackURL(url)
                musicViewModel.updatePermissionStatus(.allowed)
            }
        }
    }
}
