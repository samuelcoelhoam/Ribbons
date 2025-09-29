//
//  MusicModels.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 07/08/25.
//
 
import Foundation

struct ArtistData {
    let id: String
    let name: String
    let imageUrl: String?
    let genre: String?
    let totalPlays: Int
    var service: Service?
    var comment: String?
    

    init(data: SpotifyArtist) {
        self.id = data.id ?? UUID().uuidString
        self.name = data.name ?? "Unknown"
        self.imageUrl = data.images?.first?.url
        self.genre = data.genres?.first
        self.totalPlays = 1
        self.service = .spotify
    }
    

    init(
        id: String,
        name: String = "Unknown",
        imageUrl: String? = nil,
        genre: String? = nil,
        totalPlays: Int = 0,
        service: Service? = nil
    ) {
        self.id = id
        self.name = name
        self.imageUrl = imageUrl
        self.genre = genre
        self.totalPlays = totalPlays
        self.service = service
    }
}

struct AlbumData {
    let id: String
    let name: String
    let artist: String?
    let imageUrl: String?
    let totalPlays: Int?
    var service: Service?
    var comment: String?
    

    init(data: SpotifyAlbum) {
        self.id = data.id ?? UUID().uuidString
        self.name = data.name ?? "Unknown"
        self.artist = data.artists?.first?.name
        self.imageUrl = data.images?.first?.url
        self.totalPlays = 1
        self.service = .spotify
    }
    

    init(
        id: String = UUID().uuidString,
        name: String = "Unknown",
        artist: String? = nil,
        imageUrl: String? = nil,
        totalPlays: Int? = nil,
        service: Service? = nil
    ) {
        self.id = id
        self.name = name
        self.artist = artist
        self.imageUrl = imageUrl
        self.totalPlays = totalPlays
        self.service = service
    }
}

struct TrackData {
    let id: String
    let name: String
    let artist: ArtistData?
    let album: AlbumData?
    let imageUrl: String?
    let totalPlays: Int?
    var service: Service?
    var comment: String?
    

    init(
        id: String,
        name: String,
        artist: ArtistData? = nil,
        album: AlbumData? = nil,
        imageUrl: String? = nil,
        totalPlays: Int? = nil,
        service: Service? = nil
    ) {
        self.id = id
        self.name = name
        self.artist = artist
        self.album = album
        self.imageUrl = imageUrl
        self.totalPlays = totalPlays
        self.service = service
    }
}

struct AlbumKey: Hashable {
    let title: String
    let artist: String
}
