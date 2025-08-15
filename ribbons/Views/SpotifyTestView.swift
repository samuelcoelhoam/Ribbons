//
//  ContentView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 01/08/25.
//

import SwiftUI

struct SpotifyTestView: View {
    @ObservedObject var musicViewModel: MusicViewModel
    @ObservedObject var exploreViewModel = ExploreViewModel()
    
    var body: some View {
        VStack (spacing: 16) {
            Text("Conecte sua música")
                .font(.title)
            
            Text("Texto breve de como funciona, texto breve de como funciona, texto breve de como funciona")
                .font(.headline)
            
            HStack (spacing: 32) {
                VStack {
                    Button {
                        musicViewModel.loginWithSpotify()
                    } label: {
                        Rectangle()
                            .fill(.gray)
                            .frame(width: 100, height: 80)
                    }
                    Text("Spotify")
                }
                
                VStack {
                    Button {
                        Task {
                            await exploreViewModel.loadTopAlbums()
                        }
                    } label: {
                        Rectangle()
                            .fill(.gray)
                            .frame(width: 100, height: 80)
                    }
                    Text("Buscar albums")
                }
            }
            
            TopAlbums(exploreViewModel: exploreViewModel)

            Text(musicViewModel.statusMessage)
        }
        .padding()
        .onReceive(NotificationCenter.default.publisher(for: .spotifyCallback)) { notification in
            if let url = notification.object as? URL {
                musicViewModel.handleCallbackURL(url)
            }
        }
    }
}

#Preview {
    MusicView(musicViewModel: MusicViewModel())
}
