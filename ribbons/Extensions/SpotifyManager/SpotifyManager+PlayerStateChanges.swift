//
//  SpotifyManager+PlayerStateChanges.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 05/08/25.
//

import Foundation

extension SpotifyManager {
    
    func playerStateDidChange(_ playerState: SPTAppRemotePlayerState) {
        print("player state changed")
    }
}
