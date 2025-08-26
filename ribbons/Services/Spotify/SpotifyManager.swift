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
final class SpotifyManager: NSObject, ObservableObject, SPTAppRemoteDelegate {
    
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

    lazy var appRemote: SPTAppRemote = {
        let appRemote = SPTAppRemote(configuration: configuration, logLevel: .debug)
        appRemote.connectionParameters.accessToken = self.accessToken
        appRemote.delegate = self
        return appRemote
    }()
    
    override init() {
        super.init()
        connectCancellable = NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)
            .receive(on: DispatchQueue.main)
            .sink { _ in
                self.connect()
            }
        
        disconnectCancellable = NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)
            .receive(on: DispatchQueue.main)
            .sink { _ in
                self.disconnect()
            }
    }
    
    func setAccessToken(from url: URL) {
        let parameters = appRemote.authorizationParameters(from: url)
        
        if let accessToken = parameters?[SPTAppRemoteAccessTokenKey] {
            appRemote.connectionParameters.accessToken = accessToken
            self.accessToken = accessToken
        } else if let errorDescription = parameters?[SPTAppRemoteErrorDescriptionKey] {
            print("\(errorDescription)")
        }
    }
    
    func authorize() {
        self.appRemote.authorizeAndPlayURI("")
    }

    func connect() {
        if let _ = self.appRemote.connectionParameters.accessToken {
            appRemote.connect()
        }
    }

    func disconnect() {
        if appRemote.isConnected {
            appRemote.disconnect()
        }
    }
    
    func requestAuthorization() {
        if !appRemote.isConnected {
            authorize()
        }
    }

}
