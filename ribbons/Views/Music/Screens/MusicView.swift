//
//  ContentView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 01/08/25.
//

import SwiftUI

struct MusicView: View {
    @ObservedObject var musicViewModel: MusicViewModel
    
    var body: some View {
        VStack (spacing: 16) {
            Text("Conecte sua música")
                .font(.title)
            
            Text("Texto breve de como funciona, texto breve de como funciona, texto breve de como funciona")
                .font(.headline)
            
            HStack (spacing: 32) {
                VStack {
                    Button {
                        UserDefaults.standard.set(MusicService.spotify.rawValue, forKey: userDefaultsKey)
                        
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
                        UserDefaults.standard.set(MusicService.apple.rawValue, forKey: userDefaultsKey)
                        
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
        .padding()
    }
}

#Preview {
    MusicView(musicViewModel: MusicViewModel())
}
