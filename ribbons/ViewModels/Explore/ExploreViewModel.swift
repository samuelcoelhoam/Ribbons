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
    @Published var topAlbums: [AlbumData] = []
    @Published var topArtists: [ArtistData] = []
    @Published var tracks: [String] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    private let statsService = MusicStatsService()
    private let spotifyService = SpotifyManager.shared
    private let userDefaultsMusicService = ConnectedServices.musicService
    
    func loadTopAlbumsFromAppleMusic() async {
        do {
            topAlbums = try await statsService.fetchMostPlayedAlbums()
        } catch {
            print("Erro ao buscar álbuns mais ouvidos: \(error)")
        }
    }
    
    func loadTopArtistsFromAppleMusic() async {
        do {
            topArtists = try await statsService.fetchMostPlayedArtists()
        } catch {
            print("Erro ao buscar artistas mais ouvidos: \(error)")
        }
    }
    
    func loadTopAlbumsFromSpotify() {
        isLoading = true
        errorMessage = nil
        
        spotifyService.getRefreshToken()
        
        Task {
            do {
                self.topAlbums = try await spotifyService.fetchAlbums()
                print("cheguei simmm a fzr top albums")
            } catch {
                self.errorMessage = "Erro ao buscar albums: \(error.localizedDescription)"
            }
            
            self.isLoading = false
        }
    }
    
    func loadRecentlyPlayedFromSpotify() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let trackNames = try await spotifyService.fetchLatestTracks()
                self.tracks = trackNames
            } catch {
                self.errorMessage = "Erro ao buscar músicas: \(error.localizedDescription)"
            }
            
            isLoading = false
        }
    }
    
    func loadTopArtistsFromSpotify() {
        isLoading = true
        errorMessage = nil
        
        spotifyService.getRefreshToken()
        
        Task {
            do {
                let topArtists = try await spotifyService.fetchTopArtists()
                self.topArtists = topArtists
            } catch {
                self.errorMessage = "Erro ao buscar artistas: \(error.localizedDescription)"
            }
            
            self.isLoading = false
        }
    }
    
    func loadTopArtist() async {
        
        print("função do load artists foi chamada")
        let streamingService = UserDefaults.standard.musicService(forKey: userDefaultsMusicService)
        
        if  streamingService == .undefined {
            print("Nenhum serviço de streaming selecionado.")
            return
        }
        
        if streamingService == .spotify {
            print("Serviço: \(MusicService.spotify.rawValue)")
            loadTopArtistsFromSpotify()
        }
        
        if streamingService == .appleMusic {
            print("Serviço: \(MusicService.appleMusic.rawValue)")
            await loadTopArtistsFromAppleMusic()
        }
    }
    
    
    func loadTopAlbums() async {
        
        print("função do load albums foi chamada")
        let streamingService = UserDefaults.standard.musicService(forKey: userDefaultsMusicService)
        
        if  streamingService == .undefined {
            print("Nenhum serviço de streaming selecionado.")
            return
        }
        
        if streamingService == .spotify {
            print("Serviço: \(MusicService.spotify.rawValue)")
            loadTopAlbumsFromSpotify()
        }
        
        if streamingService == .appleMusic {
            print("Serviço: \(MusicService.appleMusic.rawValue)")
            await loadTopAlbumsFromAppleMusic()
        }
    }
}
