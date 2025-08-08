//
//  SpotifyManager+DataRequest.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 07/08/25.
//

import Foundation

extension SpotifyManager {
    
    func requestWebAcessToken() {
        var components = URLComponents()
        components.scheme = "https"
        components.host = APIConstants.authHost
        components.path = "/api/token"
        
    }
    
    // MARK: Recently Played from Spotify
    
    func createURLRequestRecentlyPlayed() -> URLRequest? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = APIConstants.apiHost
        components.path = "/v1/me/player/recently-played"
        
        components.queryItems = [
            URLQueryItem(name: "limit", value: "10")
        ]
        
        guard let url = components.url else {
            print("URL inválida")
            return nil
        }
        
       let token = UserDefaults.standard.string(forKey: "access_token")

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.addValue("Bearer " + (token ?? "00"), forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        print("Corpo do request: \(request)")
        
        return request
    }
    
    func fetchLatestTracks() async throws -> [String] {
        guard let urlRequest = createURLRequestRecentlyPlayed() else {throw NetworkErrors.invalidURL}
        print("a url do request: \(urlRequest)")
        
        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        if let httpResponse = response as? HTTPURLResponse {
            print("Status code: \(httpResponse.statusCode)")
            if httpResponse.statusCode != 200 {
                print("Resposta: \(String(data: data, encoding: .utf8) ?? "No body")")
            }
        }
        
        let decoder = JSONDecoder()
        let results = try decoder.decode(RecentlyPlayedResponse.self, from: data)
        
        print(results)
        
        return []
    }
    
    // MARK: Top Artist from Spotify
    
    func createURLRequestTopArtists() -> URLRequest? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = APIConstants.apiHost
        components.path = "/v1/me/top/artists"
        
        components.queryItems = [
            URLQueryItem(name: "limit", value: "3"),
            URLQueryItem(name: "time_range", value: "medium_term"),
            URLQueryItem(name: "offset", value: "0")
        ]
        
        guard let url = components.url else {
            print("URL inválida")
            return nil
        }
        
       let token = UserDefaults.standard.string(forKey: "access_token")

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.addValue("Bearer " + (token ?? "00"), forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        print("Corpo do request: \(request)")
        
        return request
    }
    
    func fetchTopArtists() async throws -> [ArtistData] {
        guard let urlRequest = createURLRequestTopArtists() else {throw NetworkErrors.invalidURL}
        print("a url do request: \(urlRequest)")
        
        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        if let httpResponse = response as? HTTPURLResponse {
            print("Status code: \(httpResponse.statusCode)")
            if httpResponse.statusCode != 200 {
                print("Resposta: \(String(data: data, encoding: .utf8) ?? "No body")")
                
                if httpResponse.statusCode == 401 {
                    getRefreshToken()
                }
            }
        }
        
        let decoder = JSONDecoder()
        let results = try decoder.decode(TopArtistResponse.self, from: data)
        
        let simplifiedArtists = results.items.map { artist in
            ArtistData(
                id: artist.id,
                name: artist.name,
                imageUrl: artist.images.first?.url,
                totalPlays: artist.popularity
            )
        }
        
        print(simplifiedArtists)

        return simplifiedArtists
    }
    
}
