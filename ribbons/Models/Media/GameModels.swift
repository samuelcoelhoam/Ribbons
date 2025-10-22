//
//  GameModels.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 09/08/25.
//

import SwiftUI

// MARK: - Twitch / IGDB

struct TwitchGame: Decodable {
    let id: String
    let name: String
    let box_art_url: String?
    let slug: String?
}

extension TwitchGame {
    
    func imageUrl(size: CGSize = CGSize(width: 600, height: 800)) -> String? {
        guard let url = box_art_url else { return nil }
        return url
            .replacingOccurrences(of: "{width}", with: "600")
            .replacingOccurrences(of: "{height}", with: "800")
    }
    
    func toGameData() -> GameData {
        GameData(
            id: self.id,
            name: self.name,
            imageUrl: self.imageUrl(),
            detail: "",
            totalPlaytime: 1,
            service: .twitch,
            link: self.link
        )
    }
    
    var link: String? {
        guard let slug = slug else { return nil }
        return "https://www.igdb.com/games/\(slug)"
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

struct IGDBGame: Codable, Identifiable {
    let id: Int
    let name: String
    let summary: String?
    let first_release_date: Int?
    let cover: IGDBCover?
    let artworks: [IGDBImage]?
    let logos: [IGDBImage]?
    
    var coverURL: String? {
        guard let url = cover?.url else { return nil }
        return "https:" + url.replacingOccurrences(of: "t_thumb", with: "t_cover_big")
    }
    
    var titleArtURL: String? {
        if let logo = logos?.first?.url {
            return "https:" + logo.replacingOccurrences(of: "t_thumb", with: "t_logo_med")
        }
        if let art = artworks?.first?.url {
            return "https:" + art.replacingOccurrences(of: "t_thumb", with: "t_1080p")
        }
        return coverURL
    }
}

struct IGDBImage: Codable {
    let id: Int
    let url: String
}


struct IGDBCover: Codable {
    let id: Int
    let url: String
}


// MARK: - Steam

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
    
    var iconURL: String? {
        guard let hash = img_icon_url else { return nil }
        return "https://media.steampowered.com/steamcommunity/public/images/apps/\(appid)/\(hash).jpg"
    }
    
    var logoURL: String {
        "https://cdn.cloudflare.steamstatic.com/steam/apps/\(appid)/logo.png"
    }
    
    var capsuleURL: String {
        "https://cdn.cloudflare.steamstatic.com/steam/apps/\(appid)/capsule_616x353.jpg"
    }
    
    var heroURL: String {
        "https://cdn.cloudflare.steamstatic.com/steam/apps/\(appid)/library_600x900.jpg"
    }
    
    var link: String {
        "https://store.steampowered.com/app/\(appid)"
    }
}

extension SteamGame {
    func toGameData() -> GameData {
        GameData(
            id: String(appid),
            name: name,
            imageUrl: logoURL,
            detail: "",
            totalPlaytime: playtime_forever,
            service: .steam,
            link: self.link
        )
    }
}

extension IGDBGame {
    func toGameData() -> GameData {
        GameData(
            id: String(id),
            name: name,
            imageUrl: coverURL ?? "",
            detail: summary ?? "",
            totalPlaytime: 0,
            service: .twitch,
            link: "https://www.igdb.com/games/\(name.replacingOccurrences(of: " ", with: "-").lowercased())"
        )
    }
}



// MARK: - GameData unificado

struct GameData {
    let id: String
    let name: String
    let imageUrl: String?
    let detail: String?
    let totalPlaytime: Int
    var service: Service?
    var comment: String?
    var link: String?
}

// MARK: - Steam Errors

enum SteamError: Error {
    case invalidURL
    case profileNotFound
    case noGamesFound
    case badResponse
}
