//
//  SpotifyManager+PlayerState.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 05/08/25.
//
import Foundation
import SpotifyiOS

@MainActor
extension SpotifyManager: SPTAppRemotePlayerStateDelegate {
    
    func appRemoteDidEstablishConnection(_ appRemote: SPTAppRemote) {
        self.appRemote = appRemote
        self.appRemote.playerAPI?.delegate = self
        self.appRemote.playerAPI?.subscribe(toPlayerState: { (result, error) in
            if let error = error {
                print("Error subscribing to player state: \(error.localizedDescription)")
            } else {
                print("Successfully subscribed to player state")
            }
        })
    }
}
