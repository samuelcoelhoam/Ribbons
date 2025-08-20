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
    
    func createURLRequestTracksFromLibrary() -> URLRequest? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = APIConstants.apiHost
        components.path = "/v1/me/tracks"
        
        components.queryItems = [
            URLQueryItem(name: "limit", value: "10"),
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
    
    func fetchLatestTracks() async throws -> [Track] {
        guard let urlRequest = createURLRequestTracksFromLibrary() else {
            throw NetworkErrors.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        
        if let httpResponse = response as? HTTPURLResponse {
            print("Status code: \(httpResponse.statusCode)")
            if httpResponse.statusCode != 200 {
                print("Resposta: \(String(data: data, encoding: .utf8) ?? "No body")")
            }
        }
        
        let decoder = JSONDecoder()
        let results = try decoder.decode(RecentlyPlayedResponse.self, from: data)
        
        // pega só as músicas
        let tracks = results.items?.compactMap { $0.track } ?? []
        
        return tracks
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
    
    func performRequest(_ request: URLRequest) async throws -> Data {
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                if httpResponse.statusCode == 401 {
                    print("⚠️ Token expirado, tentando refresh...")
                    let refreshed = await getRefreshToken()
                    if refreshed {
                        var retriedRequest = request
                        if let newToken = UserDefaults.standard.string(forKey: "access_token") {
                            retriedRequest.setValue("Bearer \(newToken)", forHTTPHeaderField: "Authorization")
                        }
                        let (retryData, retryResponse) = try await URLSession.shared.data(for: retriedRequest)
                        if let retryHttp = retryResponse as? HTTPURLResponse, retryHttp.statusCode == 200 {
                            return retryData
                        } else {
                            throw NetworkErrors.authenticationError
                        }
                    } else {
                        throw NetworkErrors.authenticationError
                    }
                }
            }
            
            return data
        } catch {
            print("Erro performRequest:", error)
            throw error
        }
    }
    
    func fetchTopArtists() async throws -> [ArtistData] {
        guard let request = createURLRequestTopArtists() else {
            throw NetworkErrors.invalidURL
        }

        let data = try await performRequest(request)
        let results = try JSONDecoder().decode(TopArtistResponse.self, from: data)
        
        return results.items.map { artist in
            ArtistData(
                id: artist.id ?? "",
                name: artist.name ?? "",
                imageUrl: artist.images?.first?.url,
                genre: artist.genres?.first,
                totalPlays: artist.popularity ?? 0,
                service: .spotify
            )
        }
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
        guard let request = createURLRequestAlbumsFromLibrary() else {
            throw NetworkErrors.invalidURL
        }

        let data = try await performRequest(request)
        
        let decoder = JSONDecoder()
        let results = try decoder.decode(SavedAlbumResponse.self, from: data)
        
        let simplified = results.items.map { savedAlbum in
            AlbumData(
                id: UUID().uuidString,
                name: savedAlbum.album.name ?? "",
                artist: savedAlbum.album.artists?.first?.name,
                imageUrl: savedAlbum.album.images?.first?.url,
                totalPlays: savedAlbum.album.popularity ?? 0,
                service: .spotify
            )
        }
        
        return simplified
    }

}
