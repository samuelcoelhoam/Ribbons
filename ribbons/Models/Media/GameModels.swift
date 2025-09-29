//
//  GameModels.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 09/08/25.
//

import SwiftUI

struct TwitchGame: Decodable {
    let id: String
    let name: String
    let box_art_url: String?
}

extension TwitchGame {
    
    func imageUrl(size: CGSize = CGSize(width: 600, height: 800)) -> String? {
        guard let url = box_art_url else { return nil }
        return url
            .replacingOccurrences(of: "{width}", with: "\(Int(size.width))")
            .replacingOccurrences(of: "{height}", with: "\(Int(size.height))")
    }
    
    func toGameData() -> GameData {
        GameData(
            id: self.id,
            name: self.name,
            imageUrl: self.imageUrl(),
            detail: "",
            totalPlaytime: 1,
            service: .twitch
        )
    }
    
}

struct TwitchSearchCategoriesResponse: Decodable {
    let data: [TwitchGame]
}

struct TwitchTokenResponse: Decodable {
    let access_token: String
    let expires_in: Int
    let token_type: String
}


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
    var comment: String?
}
enum SteamError: Error {
    case invalidURL
    case profileNotFound
    case noGamesFound
    case badResponse
}
