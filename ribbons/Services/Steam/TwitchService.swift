//
//  TwitchService.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 18/09/25.
//

import Foundation
import Combine
import CryptoKit

struct TwitchGame: Decodable {
    let id: String
    let name: String
    let box_art_url: String?
}

extension TwitchGame {
    
    func toGameData() -> GameData {
        let game = GameData(
            id: self.id,
            name: self.name,
            imageUrl: self.box_art_url,
            detail: "",
            totalPlaytime: 1,
            service: .twitch)
        
        return game
        
    }
    
}

struct TwitchSearchCategoriesResponse: Decodable {
    let data: [TwitchGame]
}

class TwitchGamesService {
    static let shared = TwitchGamesService()
    
    private let clientID: String
    private let clientSecret: String
    private let bearerToken: String
    
    init(clientID: String = "v8h9tmmxdkpcu28dwniym54oxiraod", clientSecret: String = "h7lirlz4h56szapd7636r6zbpk9re5") {
        self.clientID = clientID
        self.clientSecret = clientSecret
        self.bearerToken = ""
    }
    
    func getAccessToken() -> AnyPublisher<String, Error> {
        let url = URL(string: "https://id.twitch.tv/oauth2/token")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = "client_id=\(clientID)&client_secret=\(clientSecret)&grant_type=client_credentials"
        request.httpBody = body.data(using: .utf8)
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .tryMap { output in
                guard let response = output.response as? HTTPURLResponse,
                      200..<300 ~= response.statusCode else {
                    throw URLError(.badServerResponse)
                }
                return output.data
            }
            .decode(type: TwitchTokenResponse.self, decoder: JSONDecoder())
            .map { $0.access_token }
            .eraseToAnyPublisher()
    }
    
    
    
    
    func searchGames(query: String, first: Int = 20) -> AnyPublisher<[TwitchGame], Error> {
        return getAccessToken()
            .flatMap { token -> AnyPublisher<[TwitchGame], Error> in
                guard let queryEncoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
                      var components = URLComponents(string: "https://api.twitch.tv/helix/search/categories") else {
                    return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
                }
                
                components.queryItems = [
                    URLQueryItem(name: "query", value: queryEncoded),
                    URLQueryItem(name: "first", value: String(first))
                ]
                
                guard let url = components.url else {
                    return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
                }
                
                var request = URLRequest(url: url)
                request.httpMethod = "GET"
                request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
                request.setValue(self.clientID, forHTTPHeaderField: "Client-Id")
                
                return URLSession.shared.dataTaskPublisher(for: request)
                    .tryMap { output in
                        guard let response = output.response as? HTTPURLResponse,
                              200..<300 ~= response.statusCode else {
                            throw URLError(.badServerResponse)
                        }
                        return output.data
                    }
                    .decode(type: TwitchSearchCategoriesResponse.self, decoder: JSONDecoder())
                    .map { $0.data }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
}


struct TwitchTokenResponse: Decodable {
    let access_token: String
    let expires_in: Int
    let token_type: String
}
