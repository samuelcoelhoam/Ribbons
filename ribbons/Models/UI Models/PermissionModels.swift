//
//  PermissionType.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 08/08/25.
//

enum PermissionStatus: String {
    case denied
    case undefined
    case allowed
    case skipped
}

enum MusicService: String {
    case undefined
    case spotify
    case appleMusic
}

struct PermissionAccess {
    static let musicPermission = "musicPermission"
    static let gamePermission = "gamePermission"
    static let bookPermission = "bookPermission"
    static let videoPermission = "videoPermission"
}

struct UserDefaultsKeys {
    static let steamProfileURL = "steamProfileURL"
    static let spotifyProfileURL = "spotifyProfileURL"
    static let hardCoverProfileKey = "hardCoverProfileKey"
}

struct ConnectedServices {
    static let musicService = "musicService"
    static let streamService = "streamService"
}
