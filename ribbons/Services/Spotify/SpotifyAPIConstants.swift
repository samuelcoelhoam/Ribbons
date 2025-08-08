//
//  SpotifyAPIConstants.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 07/08/25.
//

import Foundation

enum APIConstants {
    static let apiHost      = "api.spotify.com"
    static let authHost     = "accounts.spotify.com"
    static let clientID     = "13c2e69a32bc49208cf63e39d041d986"
    static let redirectURI  = "spotify-ios-quick-start://spotify-login-callback"
    static let responseType = "token"
    static let scopes       = "user-read-private user-read-email user-read-recently-played user-top-read user-library-read"
    
    static var authParams = [
        "response_type": responseType,
        "client_ID"    : clientID,
        "redirect_uri" : redirectURI,
        "scope"        : scopes
    ]
    
}
