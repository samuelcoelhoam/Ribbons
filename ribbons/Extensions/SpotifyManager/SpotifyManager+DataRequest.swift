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
                    await getRefreshToken()
                }
            }
        }
        
        let decoder = JSONDecoder()
        let results = try decoder.decode(TopArtistResponse.self, from: data)
        
        let simplifiedArtists = results.items.map { artist in
            ArtistData(
                id: artist.id ?? "",
                name: artist.name ?? "",
                imageUrl: artist.images?.first?.url,
                genre: artist.genres?.first,
                totalPlays: artist.popularity ?? 0
            )
        }
        
        print("artistas: \(simplifiedArtists)")

        return simplifiedArtists
    }
    
    // MARK: Albums from Spotify
    
    func createURLRequestAlbumsFromLibrary() -> URLRequest? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = APIConstants.apiHost
        components.path = "/v1/me/albums"
        
        components.queryItems = [
            URLQueryItem(name: "limit", value: "1"),
            URLQueryItem(name: "market", value: "ES"),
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
    
    func fetchAlbums() async throws -> [AlbumData] {
        guard let urlRequest = createURLRequestAlbumsFromLibrary() else {throw NetworkErrors.invalidURL}
        print("a url do request: \(urlRequest)")
        
        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        if let httpResponse = response as? HTTPURLResponse {
            print("Status code: \(httpResponse.statusCode)")
            if httpResponse.statusCode != 200 {
                print("Resposta: \(String(data: data, encoding: .utf8) ?? "No body")")
                
                if let httpResponse = response as? HTTPURLResponse {
                    if httpResponse.statusCode == 401 {
                        let refreshSuccess = await getRefreshToken()
                        if refreshSuccess {
                            return try await fetchAlbums()
                        } else {
                            throw NetworkErrors.authenticationError
                        }
                    }
                }
            }
        }
        
        do {
            let decoder = JSONDecoder()
            if let rawString = String(data: data, encoding: .utf8) {
                print("JSON recebido (RAW):", rawString)
            }
            let results = try decoder.decode(SavedAlbumResponse.self, from: data)
            print("results dos albums: \(results)")
            print("chegou no simplified albums")
            let simplifiedAlbums = results.items.map { savedAlbum in
                AlbumData(
                    id: UUID().uuidString,
                    name: savedAlbum.album.name ?? "",
                    artist: savedAlbum.album.artists?.first?.name,
                    imageUrl: savedAlbum.album.images?.first?.url,
                    totalPlays: savedAlbum.album.popularity ?? 0
                )
            }

            print("albums: \(simplifiedAlbums)")
            return simplifiedAlbums
        } catch {
            print("Erro ao decodificar SavedAlbumResponse: \(error)")
            print("JSON recebido:\n\(String(data: data, encoding: .utf8) ?? "Não foi possível converter")")
            throw error
        }
    }
}
