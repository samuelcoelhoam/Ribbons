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
    var link: String?
    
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
        self.link = "https://music.apple.com/artist/\(id)"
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
    var link: String?   // 👈 link para Apple Music
    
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
        self.link = "https://music.apple.com/album/\(id)"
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
    var link: String?
    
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
        self.link = "https://music.apple.com/track/\(id)"
    }
}

struct AlbumKey: Hashable {
    let title: String
    let artist: String
}
