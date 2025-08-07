//
//  ContentView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 01/08/25.
//

import SwiftUI

struct MusicView: View {
    @ObservedObject var musicViewModel: MusicViewModel
    @StateObject private var spotifyManager = SpotifyManager()
    
    var body: some View {
        VStack (spacing: 16) {
            Text("Conecte sua música")
                .font(.title)
            
            Text("Texto breve de como funciona, texto breve de como funciona, texto breve de como funciona")
                .font(.headline)
            
            HStack (spacing: 32) {
                VStack {
                    Button {
                        spotifyManager.requestAuthorization()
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
                            await musicViewModel.requestAppleMusicAuthorization()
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
        .onOpenURL { url in
            spotifyManager.setAccessToken(from: url)
        }
        .environmentObject(spotifyManager)
        .padding()
    }
}

#Preview {
    MusicView(musicViewModel: MusicViewModel())
}
