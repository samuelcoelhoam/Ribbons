//
//  AlbumPlayCount.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//


import MusicKit

struct AlbumPlayCount {
    let album: Album
    let totalPlays: Int
}

@MainActor
class MusicStatsService {
    
    /// Busca os álbuns mais ouvidos do usuário (Top N)
    func fetchMostPlayedAlbums(limit: Int = 10) async throws -> [AlbumPlayCount] {

        var request = MusicLibraryRequest<Song>()
//        request.sort(by: \.playCount, ascending: false)
        request.limit = 200 // pega mais músicas para ter dados suficientes
        
        let response = try await request.response()
        let playedSongs = response.items
        print(playedSongs)
//         3. Agrupa músicas por título do álbum
        var albumPlayDict: [String: Int] = [:]
        for song in playedSongs {
            guard let albumTitle = song.albumTitle else { continue }
            let plays = song.playCount ?? 0
            albumPlayDict[albumTitle, default: 0] += plays
        }
        
        // 4. Ordena e pega os top N pelo total de plays
        let sortedAlbumsByTitle = albumPlayDict.sorted { $0.value > $1.value }
        let topAlbumTitles = Array(sortedAlbumsByTitle.prefix(limit))
        
        // 5. Para cada álbum do Top N, busca os metadados completos via MusicCatalogSearchRequest
        var allAlbums: [AlbumPlayCount] = []
        for (title, plays) in topAlbumTitles {
            if let album = try await searchAlbumByTitle(title, ) {
                allAlbums.append(AlbumPlayCount(album: album, totalPlays: plays))
            }
        }
        print(topAlbums)
        print("dsa")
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
}
