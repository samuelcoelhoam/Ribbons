//
//  ContentView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 01/08/25.
//

import SwiftUI

struct MusicView: View {
    @StateObject private var musicViewModel = MusicViewModel()
    @StateObject private var spotifyViewModel = SpotifyAuthViewModel()
    
    var body: some View {
        VStack (spacing: 16) {
            Text("Conecte sua música")
                .font(.title)
            
            Text("Texto breve de como funciona, texto breve de como funciona, texto breve de como funciona")
                .font(.headline)
            
            Button("Carregar músicas") {
                spotifyViewModel.loadTopArtists()
            }

            
            HStack (spacing: 32) {
                VStack {
                    Button {
                        spotifyViewModel.loginWithSpotify()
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
                            await musicViewModel.requestMusicAuthorization()
                        }
                    } label: {
                        Rectangle()
                            .fill(.gray)
                            .frame(width: 100, height: 80)
                    }
                    Text("Apple Music")
                }
            }
            
            Text(musicViewModel.statusMessage)
        }
        .onReceive(NotificationCenter.default.publisher(for: .spotifyCallback)) { notification in
            if let url = notification.object as? URL {
                spotifyViewModel.handleCallbackURL(url)
            }
        }

        .padding()
    }
}

#Preview {
    MusicView()
}
