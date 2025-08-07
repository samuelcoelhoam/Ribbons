//
//  ContentView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import SwiftUI

struct RootView: View {
    @StateObject private var musicViewModel = MusicViewModel()

    var body: some View {
        Group {
            if musicViewModel.isMusicAuthorized {
                ExploreView()
            } else {
                MusicView(musicViewModel: musicViewModel)
            }
        }
        .animation(.easeInOut, value: musicViewModel.isMusicAuthorized)
    }
}
