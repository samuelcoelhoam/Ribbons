//
//  SpotifyManager+ConnectionIssues.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 05/08/25.
//

import Foundation
import SpotifyiOS

@MainActor
extension SpotifyManager {

    func appRemote(_ appRemote: SPTAppRemote, didFailConnectionAttemptWithError error: Error?) {
        print("connection errors")
    }
    
    func appRemote(_ appRemote: SPTAppRemote, didDisconnectWithError error: Error?) {
        print("connection errors")
    }
}
