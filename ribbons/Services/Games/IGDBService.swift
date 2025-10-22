//
//  IGDBService.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 20/10/25.
//

import Foundation
import Combine
import CryptoKit

class IGDBService {
    static let shared = IGDBService()
    
    private var clientID = "YOUR_TWITCH_CLIENT_ID"
    private var clientSecret = "YOUR_TWITCH_CLIENT_SECRET"
    
    private var cancellables = Set<AnyCancellable>()
    private var token: String?
    
    init(clientID: String = "v8h9tmmxdkpcu28dwniym54oxiraod", clientSecret: String = "h7lirlz4h56szapd7636r6zbpk9re5") {
        self.clientID = clientID
        self.clientSecret = clientSecret
    }
    
    // MARK: - Token
    
    func getAccessToken() -> AnyPublisher<String, Error> {
        if let token = token {
            return Just(token)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
        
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
            .map { [weak self] in
                self?.token = $0.access_token
                return $0.access_token
            }
            .eraseToAnyPublisher()
    }
    
    // MARK: - Game Search (IGDB)
    
    func searchGames(query: String, limit: Int = 20) -> AnyPublisher<[IGDBGame], Error> {
        getAccessToken()
            .flatMap { token -> AnyPublisher<[IGDBGame], Error> in
                var request = URLRequest(url: URL(string: "https://api.igdb.com/v4/games")!)
                request.httpMethod = "POST"
                request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
                request.setValue(self.clientID, forHTTPHeaderField: "Client-ID")
                request.setValue("application/json", forHTTPHeaderField: "Accept")
                
                // IGDB Query Language
                let body = """
                search "\(query)";
                fields id, name, summary, first_release_date, cover.url;
                limit \(limit);
                """
                
                request.httpBody = body.data(using: .utf8)
                
                return URLSession.shared.dataTaskPublisher(for: request)
                    .tryMap { output in
                        guard let response = output.response as? HTTPURLResponse,
                              200..<300 ~= response.statusCode else {
                            throw URLError(.badServerResponse)
                        }
                        return output.data
                    }
                    .decode(type: [IGDBGame].self, decoder: JSONDecoder())
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
}
