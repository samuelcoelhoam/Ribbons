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
}

struct UserDefaultsKeys {
    static let steamProfileURL = "steamProfileURL"
    static let spotifyProfileURL = "spotifyProfileURL"
}

struct PermissionAccess {
    static let musicPermission = "musicPermission"
    static let gamePermission = "gamePermission"
    static let bookPermission = "bookPermission"
}
