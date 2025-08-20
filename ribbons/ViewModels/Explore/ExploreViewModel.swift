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
    @Published var hardcoverBooks: [BookQuery.Data.Me.User_book.Book] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var media: [MediaItem] = []
    private let statsService = MusicStatsService()
    private let youtubeService = YoutubeViewModel()
    private let spotifyService = SpotifyManager.shared
    private let userDefaultsMusicService = ConnectedServices.musicService
    private let hardcoverService = HardcoverService.shared
    
    func loadTopAlbumsFromAppleMusic() async {
        do {
            self.media = try await statsService.fetchMostPlayedAlbums()
        } catch {
            print("Erro ao buscar álbuns mais ouvidos: \(error)")
        }
    }
    
    func loadTopArtistsFromAppleMusic() async {
        do {
            self.media.append(contentsOf: try await statsService.fetchMostPlayedArtists())
        } catch {
            print("Erro ao buscar artistas mais ouvidos: \(error)")
        }
    }
    
    func loadTopAlbumsFromSpotify() async {
        isLoading = true
        errorMessage = nil
        
        await spotifyService.getRefreshToken()
        
        Task {
            do {
                
                self.media.append(contentsOf: try await spotifyService.fetchAlbums())
                print("cheguei simmm a fzr top albums")
            } catch {
                self.errorMessage = "Erro ao buscar albums: \(error.localizedDescription)"
            }
            
            self.isLoading = false
        }
    }
    
    func loadTopArtistsFromSpotify() async {
        isLoading = true
        errorMessage = nil
        
        await spotifyService.getRefreshToken()
        
        Task {
            do {
                let topArtists = try await spotifyService.fetchTopArtists()
                self.media.append(contentsOf: topArtists)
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
            await loadTopArtistsFromSpotify()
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
            await loadTopAlbumsFromSpotify()
        }
        
        if streamingService == .appleMusic {
            print("Serviço: \(MusicService.appleMusic.rawValue)")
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
                        self?.media.append(contentsOf: self?.hardcoverBooks.map { Book(from: $0) } ?? [])
                        print("Livros carregados:", books.count)
                    }
                case .failure(let error):
                    print("Fetch error:", error.localizedDescription)
                }
            }
        }
    }
    
    @MainActor
    func loadChannels() {
        youtubeService.fetchAllSubscriptions { fetchedChannels in
            self.media.append(contentsOf: fetchedChannels)
            print("Canais carregados:", self.media)
        }
    }
    
    func loadLikedVideos() {
        youtubeService.fetchLikedVideos { fetchedVideos in
            self.media.append(contentsOf: fetchedVideos)
            print("Videos carregados:", self.media)
        }
    }
    
    func loadFeed() {
        
        Task {
            do {
                await loadTopAlbums()
                await loadTopArtist()
            }
        }
        
        loadBooks()
        loadChannels()
        loadLikedVideos()
        
        media.shuffle()
    }
}
