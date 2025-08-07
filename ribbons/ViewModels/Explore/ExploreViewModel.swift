//
//  MusicViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import Foundation
import MusicKit

@MainActor
class ExploreViewModel: ObservableObject {
    @Published var topAlbums: [AlbumPlayCount] = []
    @Published var topArtists: [ArtistPlayCount] = []
    private let statsService = MusicStatsService()
    
    func loadTopAlbums() async {
        do {
            topAlbums = try await statsService.fetchMostPlayedAlbums()
        } catch {
            print("Erro ao buscar álbuns mais ouvidos: \(error)")
        }
    }
    
    func loadTopArtists() async {
        do {
            topArtists = try await statsService.fetchMostPlayedArtists()
        } catch {
            print("Erro ao buscar artistas mais ouvidos: \(error)")
        }
    }
}
