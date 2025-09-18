//
//  AppleMusicService.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 18/09/25.
//

import Foundation
import Combine
import MusicKit


class AppleMusicService: MediaSearchService {
    
    static let shared = AppleMusicService()
    typealias Item = Artist
    
    func search(query: String) -> AnyPublisher<[Artist], Error> {
        searchArtists(query: query)
    }
    
    func searchArtists(query: String) -> AnyPublisher<[Artist], Error> {
        Future { promise in
            Task {
                do {
                    var request = MusicCatalogSearchRequest(term: query, types: [Artist.self])
                    request.limit = 20
                    let response = try await request.response()
                    
                    let artistsArray = Array(response.artists)
                    promise(.success(artistsArray))
                } catch {
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    func searchAlbum(query: String) -> AnyPublisher<[Album], Error> {
        Future { promise in
            Task {
                do {
                    var request = MusicCatalogSearchRequest(term: query, types: [Album.self])
                    request.limit = 20
                    let response = try await request.response()
                    
                    let artistsArray = Array(response.albums)
                    promise(.success(artistsArray))
                } catch {
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }
}


extension Artist {
    func toArtistData() -> ArtistData {
        let artist = ArtistData(
            id: self.id.rawValue,
            name: self.name,
            imageUrl: self.artwork?.url(width: 300, height: 300)?.absoluteString,
            genre: self.genres?.first?.name,
            totalPlays: 0,
            service: .appleMusic
        )
        return artist
    }
}


extension Album {
    
    func toAlbumData() -> AlbumData {
        let album = AlbumData(
            id: self.id.rawValue,
            name: self.title,
            artist: self.artistName,
            imageUrl: self.artwork?.url(width: 300, height: 300)?.absoluteString,
            totalPlays: 0,
            service: .appleMusic)
        
        return album
    }
}
