//
//  AlbumPlayCount.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//


import MusicKit

@MainActor
class MusicStatsService {
    
    /// Busca os álbuns mais ouvidos do usuário (Top 3)
    func fetchMostPlayedAlbums() async throws -> [AlbumData] {
        
        var request = MusicLibraryRequest<Song>()
        request.limit = 200
        
        let response = try await request.response()
        let playedSongs = response.items
        
        struct AlbumKey: Hashable {
            let title: String
            let artist: String
        }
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
                allAlbums.append(AlbumData(id: UUID().uuidString, name: album.title, artist: album.artistName, imageUrl: album.artwork?.url(width: 300, height: 300)?.absoluteString, totalPlays: plays))
            }
        }
        
        let topAlbums = Array(
            allAlbums
                .sorted(by: { $0.totalPlays > $1.totalPlays })
                .prefix(3)
        )
        
        return topAlbums
    }
    
    /// Faz uma busca no catálogo da Apple Music pelo título do álbum
    private func searchAlbumByTitle(_ title: String, artist: String) async throws -> Album? {
        let searchTerm = "\(title) \(artist)"
        
        var searchRequest = MusicCatalogSearchRequest(term: searchTerm, types: [Album.self])
        searchRequest.limit = 5 // Pode aumentar o limite para aumentar chance de encontrar o correto
        
        let response = try await searchRequest.response()
        
        // Filtrar manualmente após a resposta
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
        
        // Soma o total de execuções por artista
        var artistPlayDict: [String: Int] = [:]
        
        for song in playedSongs {
            guard let plays = song.playCount, plays > 0 else { continue }
            let artistName = song.artistName
            artistPlayDict[artistName, default: 0] += plays
        }
        
        // Ordena por mais tocados e pega os 3 principais
        let sortedArtists = artistPlayDict.sorted { $0.value > $1.value }
        let topEntries = Array(sortedArtists.prefix(3))
        
        // Busca os dados reais dos artistas no catálogo da Apple Music
        var topArtists: [ArtistData] = []
        
        for (artistName, plays) in topEntries {
            if let artist = try await searchArtistByName(artistName) {
                topArtists.append(ArtistData(id: UUID().uuidString, name: artistName, imageUrl: artist.artwork?.url(width: 300, height: 300)?.absoluteString, totalPlays: plays))
                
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
}
