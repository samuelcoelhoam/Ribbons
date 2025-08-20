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
}

struct AlbumData {
    let id: String
    let name: String
    let artist: String?
    let imageUrl: String?
    let totalPlays: Int?
    var service: Service?
}


struct TrackData {
    let id: String
    let name: String
    let artist: String?
    let imageUrl: String?
    let totalPlays: Int?
    var service: Service?
}

struct AlbumKey: Hashable {
    let title: String
    let artist: String
}
