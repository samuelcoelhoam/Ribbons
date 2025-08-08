//
//  MusicModels.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 07/08/25.
//

import Foundation

enum MusicService: String {
    case spotify
    case apple
}

let userDefaultsKey = "selectedMusicService"

struct ArtistData {
    let id: String
    let name: String
    let imageUrl: String?
    let totalPlays: Int
}

