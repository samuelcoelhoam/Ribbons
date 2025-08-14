//
//  MusicViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import Foundation
import MusicKit
import HardcoverAPI

@MainActor
class ExploreViewModel: ObservableObject {
    @Published var topAlbums: [AlbumData] = []
    @Published var topArtists: [ArtistData] = []
    @Published var tracks: [String] = []
    @Published var hardcoverBooks: [BookQuery.Data.Me.User_book.Book] = []
    @Published var ISBNndBooks: [BookFromAPI] = []
    @Published var books: [Book] = []
    @Published var channels: [Channel] = []
    @Published var videos: [Video] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    private let statsService = MusicStatsService()
    private let youtubeService = YoutubeViewModel()
    private let spotifyService = SpotifyManager.shared
    private let hardcoverService = HardcoverService.shared
    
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
        
        guard let streamingService = UserDefaults.standard.string(forKey: userDefaultsKey) else {
            print("Nenhum serviço de streaming selecionado.")
            return
        }
        
        if streamingService == MusicService.spotify.rawValue {
            print("Serviço: \(MusicService.spotify.rawValue)")
            loadTopArtistsFromSpotify()
        }
        
        if streamingService == MusicService.apple.rawValue {
            print("Serviço: \(MusicService.apple.rawValue)")
            await loadTopArtistsFromAppleMusic()
        }
    }
    
    
    func loadTopAlbums() async {
        
        print("função do load albums foi chamada")
        
        guard let streamingService = UserDefaults.standard.string(forKey: userDefaultsKey) else {
            print("Nenhum serviço de streaming selecionado.")
            return
        }
        
        if streamingService == MusicService.spotify.rawValue {
            print("Serviço: \(MusicService.spotify.rawValue)")
            loadTopAlbumsFromSpotify()
        }
        
        if streamingService == MusicService.apple.rawValue {
            print("Serviço: \(MusicService.apple.rawValue)")
            await loadTopAlbumsFromAppleMusic()
        }
    }
    
    func loadBooks() {
        HardcoverService.shared.apollo.fetch(query: BookQuery()) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    if let books = response.data?.me.first?.user_books.compactMap({ $0.book }) {
                        self?.hardcoverBooks = books
                        self?.books = self?.hardcoverBooks.map { Book(from: $0) } ?? []
                        print("Livros carregados:", books.count)
                    }
                case .failure(let error):
                    print("Fetch error:", error.localizedDescription)
                }
            }
        }
    }
    
    func loadChannels() {
        youtubeService.fetchAllSubscriptions { fetchedChannels in
            self.channels = fetchedChannels
            print("Canais carregados:", self.channels)
        }
    }
    
    func loadLikedVideos() {
        youtubeService.fetchLikedVideos { fetchedVideos in
            self.videos = fetchedVideos
            print("Videos carregados:", self.videos)
        }
    }
}
