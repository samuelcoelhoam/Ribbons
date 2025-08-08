//
//  SpotifyModels.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 07/08/25.
//

import Foundation

struct SavedAlbumResponse: Codable {
    let href: String
    let items: [SavedAlbumItem]
    let limit: Int
    let next: String?
    let offset: Int
    let previous: String?
    let total: Int
}

struct SavedAlbumItem: Codable {
    let addedAt: String?
    let album: SpotifyAlbum

    enum CodingKeys: String, CodingKey {
        case addedAt = "added_at"
        case album
    }
}

struct TopArtistResponse: Codable {
    let href: String
    let limit: Int
    let next: String?
    let offset: Int
    let previous: String?
    let total: Int
    let items: [SpotifyArtist]
}

struct SpotifyTokenResponse: Codable {
    let access_token: String
    let token_type: String
    let scope: String
    let expires_in: Int
    let refresh_token: String?
}

struct RecentlyPlayedResponse: Codable {
    let href: String?
    let limit: Int?
    let next: String?
    let cursors: Cursors?
    let total: Int?
    let items: [PlayedItem]?
}

struct Cursors: Codable {
    let after: String?
    let before: String?
}

struct PlayedItem: Codable {
    let track: Track?
    let playedAt: String?
    let context: PlaybackContext?

    enum CodingKeys: String, CodingKey {
        case track
        case playedAt = "played_at"
        case context
    }
}

struct Track: Codable {
    let album: SpotifyAlbum?
    let artists: [SpotifyArtist]?
    let availableMarkets: [String]?
    let discNumber: Int?
    let durationMs: Int?
    let explicit: Bool?
    let externalIDs: ExternalIDs?
    let externalURLs: [String: String]?
    let href: String?
    let id: String?
    let isPlayable: Bool?
    let linkedFrom: [String: String]?
    let restrictions: Restrictions?
    let name: String?
    let popularity: Int?
    let previewURL: String?
    let trackNumber: Int?
    let type: String?
    let uri: String?
    let isLocal: Bool?

    enum CodingKeys: String, CodingKey {
        case album, artists
        case availableMarkets = "available_markets"
        case discNumber = "disc_number"
        case durationMs = "duration_ms"
        case explicit
        case externalIDs = "external_ids"
        case externalURLs = "external_urls"
        case href, id
        case isPlayable = "is_playable"
        case linkedFrom = "linked_from"
        case restrictions, name, popularity
        case previewURL = "preview_url"
        case trackNumber = "track_number"
        case type, uri
        case isLocal = "is_local"
    }
}

struct Tracks: Codable {
    let href: String?
    let limit: Int?
    let next: String?
    let offset: Int?
    let previous: String?
    let total: Int?
    let items: [Track]?
}

struct Copyright: Codable {
    let text: String?
    let type: String?
}

struct ExternalIds: Codable {
    let isrc: String?
    let ean: String?
    let upc: String?
}

struct SpotifyAlbum: Codable {
    let albumType: String?
    let totalTracks: Int?
    let availableMarkets: [String]?
    let externalURLs: [String: String]?
    let href: String?
    let id: String?
    let images: [SpotifyImage]?
    let name: String?
    let releaseDate: String?
    let releaseDatePrecision: String?
    let restrictions: Restrictions?
    let type: String?
    let uri: String?
    let artists: [SpotifyArtist]?
    let tracks: Tracks?
    let copyrights: [Copyright]?
    let externalIds: ExternalIds?
    let genres: [String]?
    let label: String?
    let popularity: Int?
    let isPlayable: Bool?

    enum CodingKeys: String, CodingKey {
        case albumType = "album_type"
        case totalTracks = "total_tracks"
        case availableMarkets = "available_markets"
        case externalURLs = "external_urls"
        case href, id, images, name
        case releaseDate = "release_date"
        case releaseDatePrecision = "release_date_precision"
        case restrictions, type, uri, artists, tracks, copyrights
        case externalIds = "external_ids"
        case isPlayable = "is_playable"
        case genres, label, popularity
    }
}


struct SpotifyArtist: Codable {
    let externalUrls: ExternalUrls?
    let href: String?
    let followers: Followers?
    let genres: [String]?
    let id: String?
    let images: [SpotifyImage]?
    let name: String?
    let popularity: Int?
    let type: String?
    let uri: String?

    enum CodingKeys: String, CodingKey {
        case externalUrls = "external_urls"
        case followers
        case genres
        case href
        case id
        case images
        case name
        case popularity
        case type
        case uri
    }
}

struct ExternalUrls: Codable {
    let spotify: String?
}

struct Followers: Codable {
    let href: String?
    let total: Int?
}

struct SpotifyImage: Codable {
    let url: String?
    let height: Int?
    let width: Int?
}

struct ExternalIDs: Codable {
    let isrc: String?
    let ean: String?
    let upc: String?
}

struct Restrictions: Codable {
    let reason: String?
}

struct PlaybackContext: Codable {
    let type: String?
    let href: String?
    let externalURLs: [String: String]?
    let uri: String?

    enum CodingKeys: String, CodingKey {
        case type, href
        case externalURLs = "external_urls"
        case uri
    }
}
