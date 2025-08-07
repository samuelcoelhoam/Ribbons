//
//  MusicViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import Foundation

@MainActor
class ExploreViewModel: ObservableObject {
    @Published var topAlbums: [AlbumPlayCount] = []
    private let statsService = MusicStatsService()
    
    func loadTopAlbums() async {
        do {
            topAlbums = try await statsService.fetchMostPlayedAlbums()
        } catch {
            print("Erro ao buscar álbuns mais ouvidos: \(error)")
        }
    }
}
