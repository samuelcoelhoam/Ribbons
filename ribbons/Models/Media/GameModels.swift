//
//  GameModels.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 09/08/25.
//

import SwiftUI

struct SteamResponse: Decodable {
    struct Response: Decodable {
        let steamid: String?
        let success: Int?
    }
    let response: Response
}


struct OwnedGamesResponse: Codable {
    struct Response: Codable {
        let game_count: Int
        let games: [SteamGame]?
    }
    let response: Response
}

struct RecentlyPlayedGamesResponse: Codable {
    let response: RecentlyPlayedGames
}

struct RecentlyPlayedGames: Codable {
    let total_count: Int
    let games: [SteamGame]?
}


struct SteamGame: Codable, Identifiable {
    let appid: Int
    let name: String
    let playtime_forever: Int
    let img_icon_url: String?
    var service: Service?
    
    var id: Int { appid }
    
    var iconURL: URL? {
        guard let hash = img_icon_url else { return nil }
        return URL(string: "https://media.steampowered.com/steamcommunity/public/images/apps/\(appid)/\(hash).jpg")
    }
    
    var logoURL: URL {
        URL(string: "https://cdn.cloudflare.steamstatic.com/steam/apps/\(appid)/logo.png")!
    }
    
    var capsuleURL: URL {
        URL(string: "https://cdn.cloudflare.steamstatic.com/steam/apps/\(appid)/capsule_616x353.jpg")!
    }
    
    var heroURL: URL {
        URL(string: "https://cdn.cloudflare.steamstatic.com/steam/apps/\(appid)/library_600x900.jpg")!
    }
}

extension SteamGame {
    func toGameData() -> GameData {
        GameData(
            id: String(appid),
            name: name,
            imageUrl: logoURL.absoluteString,
            detail: "",
            totalPlaytime: playtime_forever,
            service: .steam
        )
    }
}


struct GameData {
    let id: String
    let name: String
    let imageUrl: String?
    let detail: String?
    let totalPlaytime: Int
    var service: Service?
}
enum SteamError: Error {
    case invalidURL
    case profileNotFound
    case noGamesFound
    case badResponse
}
