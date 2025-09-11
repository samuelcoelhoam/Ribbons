//
//  SpotifyManager.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 05/08/25.
//

import Foundation
import SpotifyiOS
import Combine
import CryptoKit


@MainActor
final class SpotifyManager: NSObject, ObservableObject {
    
    static let shared = SpotifyManager()
    
    let spotifyClientID = "13c2e69a32bc49208cf63e39d041d986"
    let spotifyRedirectURL = URL(string:"spotify-ios-quick-start://spotify-login-callback")!
    let scope = APIConstants.scopes
    let authUrl = URL(filePath: "https://accounts.spotify.com/authorize")
    
    private var connectCancellable: AnyCancellable?
    private var disconnectCancellable: AnyCancellable?
    
    var accessToken: String? = nil
    var refreshToken: String? = nil
    
    lazy var configuration = SPTConfiguration(
        clientID: spotifyClientID,
        redirectURL: spotifyRedirectURL
    )
}
