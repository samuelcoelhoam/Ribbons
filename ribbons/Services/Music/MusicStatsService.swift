//
//  AlbumPlayCount.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import Foundation
import MusicKit

@MainActor
class MusicStatsService {
    
    /// Busca os álbuns mais ouvidos do usuário (Top 3)
    func fetchMostPlayedAlbums() async throws -> [AlbumData] {
        
        var request = MusicLibraryRequest<Song>()
        request.limit = 201
        
        let response = try await request.response()
        let playedSongs = response.items
        
        var albumPlayDict: [AlbumKey: Int] = [:]
        
        for song in playedSongs {
            guard
                let albumTitle = song.albumTitle,
                let plays = song.playCount,
                plays > 0
            else { continue }
            
            let artistName = song.artistName
            let key = AlbumKey(title: albumTitle, artist: artistName)
            albumPlayDict[key, default: 0] += plays
        }
        
        let sortedAlbums = albumPlayDict.sorted { $0.value > $1.value }
        let allAlbumEntries = Array(sortedAlbums.prefix(10))
        
        var allAlbums: [AlbumData] = []
        for (albumKey, plays) in allAlbumEntries {
            if let album = try await searchAlbumByTitle(albumKey.title, artist: albumKey.artist) {
                allAlbums.append(AlbumData(id: UUID().uuidString, name: album.title, artist: album.artistName, imageUrl: album.artwork?.url(width: 300, height: 300)?.absoluteString, totalPlays: plays, service: .appleMusic))
            }
        }
        
        let topAlbums = Array(
            allAlbums
                .sorted(by: { $0.totalPlays ?? 0 > $1.totalPlays ?? 0 })
                .prefix(5)
        )
        
        return topAlbums
    }
    
    /// Faz uma busca no catálogo da Apple Music pelo título do álbum
    private func searchAlbumByTitle(_ title: String, artist: String) async throws -> Album? {
        let searchTerm = "\(title) \(artist)"
        
        var searchRequest = MusicCatalogSearchRequest(term: searchTerm, types: [Album.self])
        searchRequest.limit = 5
        
        let response = try await searchRequest.response()
        
        return response.albums.first {
            $0.title.compare(title, options: .caseInsensitive) == .orderedSame &&
            $0.artistName.compare(artist, options: .caseInsensitive) == .orderedSame
        }
    }
    
    /// Busca os artistas mais ouvidos do usuário (Top 3)
    func fetchMostPlayedArtists() async throws -> [ArtistData] {
        var request = MusicLibraryRequest<Song>()
        request.limit = 200
        
        let response = try await request.response()
        let playedSongs = response.items
        
        var artistPlayDict: [String: Int] = [:]
        
        for song in playedSongs {
            guard let plays = song.playCount, plays > 0 else { continue }
            let artistName = song.artistName
            artistPlayDict[artistName, default: 0] += plays
        }
        
        let sortedArtists = artistPlayDict.sorted { $0.value > $1.value }
        let topEntries = Array(sortedArtists.prefix(3))
        
        // Busca os dados reais dos artistas no catálogo da Apple Music
        var topArtists: [ArtistData] = []
        
        for (artistName, plays) in topEntries {
            if let artist = try await searchArtistByName(artistName) {
                topArtists.append(ArtistData(id: UUID().uuidString, name: artistName, imageUrl: artist.artwork?.url(width: 300, height: 300)?.absoluteString, genre: artist.genres?.first?.name, totalPlays: plays, service: .appleMusic))
            }
        }
        
        return topArtists
    }
    
    /// Faz uma busca no catálogo da Apple Music pelo nome do artista
    private func searchArtistByName(_ name: String) async throws -> Artist? {
        var searchRequest = MusicCatalogSearchRequest(term: name, types: [Artist.self])
        searchRequest.limit = 5
        
        let response = try await searchRequest.response()
        
        return response.artists.first {
            $0.name.range(of: name, options: .caseInsensitive) != nil
        }
    }
    
    func fetchLatestPlayedAlbums() async throws -> [AlbumData] {
        
        var albumRequest = MusicLibraryRequest<Album>()
        albumRequest.limit = 100 // pode ajustar conforme necessário
        let albumResponse = try await albumRequest.response()        
        var albums: [AlbumData] = []
        
        for albu in albumResponse.items {
            if let album = try await searchAlbumByTitle(albu.title, artist: albu.artistName) {
                albums.append(
                    AlbumData(
                        id: album.id.rawValue,
                        name: album.title,
                        artist: album.artistName,
                        imageUrl: album.artwork?.url(width: 300, height: 300)?.absoluteString,
                        totalPlays: 1,
                        service: .appleMusic
                    )
                )
            }
        }
        
        
        return albums
    }

    
    func fetchLatestPlayedArtists() async throws -> [ArtistData] {

        var artistRequest = MusicLibraryRequest<Artist>()
        artistRequest.limit = 50 // pode ajustar conforme necessário
        let artistResponse = try await artistRequest.response()

        var artists: [ArtistData] = []

        for artis in artistResponse.items {
            if let artist = try await searchArtistByName(artis.name) {
                artists.append(
                    ArtistData(
                        id: UUID().uuidString,
                        name: artist.name,
                        imageUrl: artist.artwork?.url(width: 300, height: 300)?.absoluteString,
                        genre: artist.genres?.first?.name,
                        totalPlays: 1,
                        service: .appleMusic
                    )
                )
            }
        }
        
        return artists
    }

    
    func fetchRecentPlaysSummary() async throws -> (albums: [AlbumData], artists: [ArtistData]) {
            
            var request = MusicLibraryRequest<Song>()
            request.limit = 50
            
            let response = try await request.response()
            let historyItems = response.items
            
            // Dicionários de contagem
            var albumCountDict: [AlbumKey: Int] = [:]
            var artistCountDict: [String: Int] = [:]
        
        for song in historyItems {
            guard let albumTitle = song.albumTitle else { continue }
            
            let artistName = song.artistName
            let albumKey = AlbumKey(title: albumTitle, artist: artistName)
            
            albumCountDict[albumKey, default: 0] += 1
            artistCountDict[artistName, default: 0] += 1
        }
            
            
            // Álbums com 3 ou mais músicas
            var albums: [AlbumData] = []
            for (albumKey, count) in albumCountDict where count >= 3 {
                if let album = try await searchAlbumByTitle(albumKey.title, artist: albumKey.artist) {
                    albums.append(
                        AlbumData(
                            id: UUID().uuidString,
                            name: album.title,
                            artist: album.artistName,
                            imageUrl: album.artwork?.url(width: 300, height: 300)?.absoluteString,
                            totalPlays: count,
                            service: .appleMusic
                        )
                    )
                }
            }
            
            // Artistas com 5 ou mais músicas 
            var artists: [ArtistData] = []
            for (artistName, count) in artistCountDict where count >= 5 {
                if let artist = try await searchArtistByName(artistName) {
                    artists.append(
                        ArtistData(
                            id: UUID().uuidString,
                            name: artistName,
                            imageUrl: artist.artwork?.url(width: 300, height: 300)?.absoluteString,
                            genre: artist.genres?.first?.name,
                            totalPlays: count,
                            service: .appleMusic
                        )
                    )
                }
            }
            
            return (albums, artists)
        }
}
