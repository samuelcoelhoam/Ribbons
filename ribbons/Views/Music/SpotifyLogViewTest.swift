//
//  SpotifyLogViewTest.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 05/08/25.
//

import SwiftUI

struct SpotifyLogViewTest: View {
    @StateObject private var spotifyManager = SpotifyManager()
    
    var body: some View {
        ZStack {
            VStack{
                
                Button {
                    if !spotifyManager.appRemote.isConnected {
                        spotifyManager.authorize()
                    }
                } label: {
                    Text("Login into Spotify")
                }
            }
        }
        
        
        .onOpenURL { url in
            spotifyManager.setAccessToken(from: url)
        }
        .environmentObject(spotifyManager)
    }
}

#Preview {
    SpotifyLogViewTest()
}
