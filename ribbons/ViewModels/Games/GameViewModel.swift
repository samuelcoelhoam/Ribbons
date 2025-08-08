//
//  GameViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 08/08/25.
//

import SwiftUI

struct SteamGame: Identifiable, Decodable {
    var id: Int { appid }
    let appid: Int
    let name: String
    let playtime_forever: Int
    let img_logo_url: String?
}

struct SteamResponse: Decodable {
    struct Response: Decodable {
        let steamid: String?
        let success: Int?
    }
    let response: Response
}

struct RecentlyPlayedGamesResponse: Decodable {
    struct Response: Decodable {
        let total_count: Int
        let games: [SteamGame]?
    }
    let response: Response
}

class GameViewModel: ObservableObject {
    @Published var topGames: [SteamGame] = []
    @Published var errorMessage: String? = nil
    @Published var isGameAuthorized: PermissionStatus = .undefined

    func loadTop3SteamGames(from profileURL: String) async {
        guard let vanity = profileURL
                .split(separator: "/").last.map(String.init) else {
            errorMessage = "URL inválida"
            return
        }
        let key = "EF2804B5A1DA442A36C69A1F69D8CDB9"
        /// Conecta ao perfil do usuário
        let resolveURL = "https://api.steampowered.com/ISteamUser/ResolveVanityURL/v1/?key=\(key)&vanityurl=\(vanity)&url_type=1"
        do {
            let (data1, resp1) = try await URLSession.shared.data(from: URL(string: resolveURL)!)
            guard let http1 = resp1 as? HTTPURLResponse, http1.statusCode == 200 else {
                throw URLError(.badServerResponse)
            }
            let r1 = try JSONDecoder().decode(SteamResponse.self, from: data1)
            guard let steamid = r1.response.steamid else {
                errorMessage = "Perfil não encontrado ou privado."
                return
            }
            /// Pega os jogos mais recentes
            let gamesURL = "https://api.steampowered.com/IPlayerService/GetRecentlyPlayedGames/v1/?key=\(key)&steamid=\(steamid)&count=3"
            let (data2, resp2) = try await URLSession.shared.data(from: URL(string: gamesURL)!)
            guard let http2 = resp2 as? HTTPURLResponse, http2.statusCode == 200 else {
                throw URLError(.badServerResponse)
            }
            let r2 = try JSONDecoder().decode(RecentlyPlayedGamesResponse.self, from: data2)
            guard let games = r2.response.games, !games.isEmpty else {
                errorMessage = "Não foi possível obter jogos. Certifique-se que a privacidade está definida como Pública."
                return
            }
            DispatchQueue.main.async {
                self.topGames = games.sorted { $0.playtime_forever > $1.playtime_forever }
            }
        } catch {
            errorMessage = "Erro ao conectar à Steam: \(error.localizedDescription)"
        }
    }
}
