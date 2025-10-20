//
//  SteamService.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 12/08/25.
//
import Foundation

struct SteamService {
    private let apiKey = "EF2804B5A1DA442A36C69A1F69D8CDB9"
    
    func getTop3Games(from profileURL: String) async throws -> [SteamGame] {
        let steamid = try await extractSteamID(from: profileURL)
        let games = try await fetchOwnedGames(for: steamid)
        return top3Games(from: games)
    }
    
    
    func extractSteamID(from urlString: String) async throws -> String {
        guard let url = URL(string: urlString) else {
            throw SteamError.invalidURL
        }
        
        let pathComponents = url.pathComponents.filter { $0 != "/" }
        guard pathComponents.count >= 2 else {
            throw SteamError.invalidURL
        }
        
        let type = pathComponents[0]
        let identifier = pathComponents[1]
        
        if type == "profiles" {
            return identifier
        } else if type == "id" {
            return try await resolveVanityURL(identifier)
        } else {
            throw SteamError.invalidURL
        }
    }
    
    func resolveVanityURL(_ vanity: String) async throws -> String {
        let urlString = "https://api.steampowered.com/ISteamUser/ResolveVanityURL/v1/?key=\(apiKey)&vanityurl=\(vanity)"
        let (data, response) = try await URLSession.shared.data(from: URL(string: urlString)!)
        
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw SteamError.badResponse
        }
        
        let result = try JSONDecoder().decode(SteamResponse.self, from: data)
        guard let steamid = result.response.steamid else {
            throw SteamError.profileNotFound
        }
        return steamid
    }
    
    func fetchOwnedGames(for steamid: String) async throws -> [SteamGame] {
        let urlString = "https://api.steampowered.com/IPlayerService/GetOwnedGames/v1/?key=\(apiKey)&steamid=\(steamid)&include_appinfo=true&include_played_free_games=true"
        let (data, response) = try await URLSession.shared.data(from: URL(string: urlString)!)
        
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw SteamError.badResponse
        }
        
        let ownedGamesResponse = try JSONDecoder().decode(OwnedGamesResponse.self, from: data)
        
        guard let games = ownedGamesResponse.response.games, !games.isEmpty else {
            throw SteamError.noGamesFound
        }
        
        return games
    }
        
    func top3Games(from games: [SteamGame]) -> [SteamGame] {
        games
            .filter { $0.playtime_forever > 0 }
            .sorted { $0.playtime_forever > $1.playtime_forever }
            .prefix(3)
            .map { $0 }
    }
    
    func fetchRecentlyPlayedGames(for steamid: String) async throws -> [SteamGame] {
        let urlString = "https://api.steampowered.com/IPlayerService/GetRecentlyPlayedGames/v1/?key=\(apiKey)&steamid=\(steamid)&count=10"
        let (data, response) = try await URLSession.shared.data(from: URL(string: urlString)!)
        
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw SteamError.badResponse
        }
        
        let recentlyPlayedResponse = try JSONDecoder().decode(RecentlyPlayedGamesResponse.self, from: data)

        guard let games = recentlyPlayedResponse.response.games, !games.isEmpty else {
            throw SteamError.noGamesFound
        }
        
        return games
    }
    
    func errorMessage(from error: Error) -> String {
        if let steamError = error as? SteamError {
            switch steamError {
            case .invalidURL:
                return "URL inválida"
            case .profileNotFound:
                return "Perfil não encontrado ou privado."
            case .noGamesFound:
                return "Não foi possível obter jogos. Certifique-se que a privacidade está definida como Pública."
            case .badResponse:
                return "Erro ao conectar à Steam."
            }
        }
        return "Erro inesperado: \(error.localizedDescription)"
    }
    
    
}

