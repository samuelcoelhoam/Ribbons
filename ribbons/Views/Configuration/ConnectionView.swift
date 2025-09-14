//
//  ConnectionView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 13/09/25.
//

import SwiftUI

struct ConnectionView: View {
    @StateObject private var musicViewModel = MusicViewModel()
    @StateObject private var gameViewModel = GameViewModel()
    @StateObject private var bookViewModel = HardcoverAPIViewModel()
    @StateObject private var youtubeViewModel = YoutubeViewModel()
    let service: Service
    
    var body: some View {
        NavigationStack {
            if service == .appleMusic {
                MusicView(musicViewModel: musicViewModel)
                    .transition(.move(edge: .bottom))
            } else if service == .steam {
                GameView(gameViewModel: gameViewModel)
                    .transition(.move(edge: .trailing))
            } else if service == .hardcover {
                BookPermissionView(bookViewModel: bookViewModel)
                    .transition(.move(edge: .trailing))
            } else if service == .youtube {
                YoutubePermissionView(videoViewModel: youtubeViewModel)
                    .transition(.move(edge: .trailing))
            }
        }
    }
}
