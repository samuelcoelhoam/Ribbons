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

    var body: some View {
            if musicViewModel.isMusicAuthorized == .undefined {
                MusicView(musicViewModel: musicViewModel)
            } else if gameViewModel.isGameAuthorized == .undefined {
                GameView(gameViewModel: gameViewModel)
            } else {
                ExploreView()
            }
        
//        .animation(.default, value: musicViewModel.isMusicAuthorized)
    }
}
