//
//  MusicViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import Foundation
import MusicKit
import HardcoverAPI
import os
import SwiftUI

@MainActor
class ExploreViewModel: ObservableObject {
    @ObservedObject var authViewModel: AuthViewModel
    @Published var hardcoverBooks: [BookQuery.Data.Me.User_book.Book] = []
    @Published var allMedia: [MediaItem] = []
    @Published var media: [MediaItem] = []
    @Published var isLoading = true
    
    private let statsService = MusicStatsService()
    let youtubeService: YoutubeViewModel
    private let spotifyService = SpotifyManager.shared
    private let userDefaultsMusicService = ConnectedServices.musicService
    private let hardcoverService = HardcoverService.shared
    
    private let logger = Logger(subsystem: "com.ribbons.app", category: "ExploreViewModel")
    
    init(authViewModel: AuthViewModel) {
        self.authViewModel = authViewModel
        youtubeService = YoutubeViewModel(userId: authViewModel.userId ?? "")
    }
    
    func saveAPIsInformations() async {
        await fetchAllAPIsInformations()
        await withTaskGroup(of: Void.self) { group in
            for mediaItem in allMedia {
                group.addTask {
                    let interest = mediaItem.toInterest()
                    let record = interest.toCKRecord()
                    
                    await withCheckedContinuation { continuation in
                        CloudKitService.shared.save(record: record) { result in
                            switch result {
                            case .success:
                                self.logger.debug("Interest salvo: \(interest.displayName)")
                            case .failure(let error):
                                self.logger.error("Erro ao salvar Interest: \(error.localizedDescription)")
                            }
                            continuation.resume()
                        }
                    }
                }
            }
        }
        print("All Media")
        print(allMedia)
        
        isLoading = false
    }
    
    func fetchAllAPIsInformations() async {
        allMedia.removeAll()
        
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await self.loadTopArtist() }
            group.addTask { await self.loadTopAlbums() }
            group.addTask { await self.loadBooks() }
            group.addTask { await self.loadChannels() }
            group.addTask { await self.loadLikedVideos() }
        }
        
        // É executado quando todas tasks acabarem
        allMedia.shuffle()
    }
    
    // MARK: - Apple Music
    
    func loadTopAlbumsFromAppleMusic() async {
        do {
            self.allMedia.append(contentsOf: try await statsService.fetchMostPlayedAlbums())
        } catch {
            logger.error("Erro ao buscar álbuns mais ouvidos: \(error.localizedDescription)")
        }
    }
    
    func loadTopArtistsFromAppleMusic() async {
        do {
            self.allMedia.append(contentsOf: try await statsService.fetchMostPlayedArtists())
        } catch {
            logger.error("Erro ao buscar artistas mais ouvidos: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Spotify
    
    func loadTopAlbumsFromSpotify() async {
        await spotifyService.getRefreshToken()
        
        Task {
            do {
                self.allMedia.append(contentsOf: try await spotifyService.fetchAlbums())
                logger.debug("Top Albums do Spotify carregados com sucesso.")
            } catch {
                logger.error("Erro ao buscar álbuns do Spotify: \(error.localizedDescription)")
               
            }
        }
    }
    
    func loadTopArtistsFromSpotify() async {
        await spotifyService.getRefreshToken()
        
        Task {
            do {
                let topArtists = try await spotifyService.fetchTopArtists()
                self.allMedia.append(contentsOf: topArtists)
                logger.debug("Top Artists do Spotify carregados com sucesso.")
            } catch {
                logger.error("Erro ao buscar artistas do Spotify: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Unified
    
    func loadTopArtist() async {
        let streamingService = UserDefaults.standard.musicService(forKey: userDefaultsMusicService)
        
        switch streamingService {
        case .undefined:
            logger.warning("Nenhum serviço de streaming selecionado para artistas.")
        case .spotify:
            logger.debug("Carregando artistas do Spotify…")
            await loadTopArtistsFromSpotify()
        case .appleMusic:
            logger.debug("Carregando artistas do Apple Music…")
            await loadTopArtistsFromAppleMusic()
        }
    }
    
    func loadTopAlbums() async {
        let streamingService = UserDefaults.standard.musicService(forKey: userDefaultsMusicService)
        
        switch streamingService {
        case .undefined:
            logger.warning("Nenhum serviço de streaming selecionado para álbuns.")
        case .spotify:
            logger.debug("Carregando álbuns do Spotify…")
            await loadTopAlbumsFromSpotify()
        case .appleMusic:
            logger.debug("Carregando álbuns do Apple Music…")
            await loadTopAlbumsFromAppleMusic()
        }
    }
    
    // MARK: - Livros / YouTube
    
    func loadBooks() {
        HardcoverService.shared.apollo.fetch(query: BookQuery()) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    if let books = response.data?.me.first?.user_books.compactMap({ $0.book }) {
                        self?.hardcoverBooks = books
                        self?.allMedia.append(contentsOf: self?.hardcoverBooks.map { Book(from: $0) } ?? [])
                        self?.logger.debug("Livros carregados: \(books.count)")
                    }
                case .failure(let error):
                    self?.logger.error("Erro ao carregar livros: \(error.localizedDescription)")
                }
            }
        }
    }
    
    @MainActor
    func loadChannels() {
        youtubeService.fetchAllSubscriptions { fetchedChannels in
            self.allMedia.append(contentsOf: fetchedChannels)
            self.logger.debug("Canais carregados: \(fetchedChannels.count)")
        }
    }
    
    func loadLikedVideos() {
        youtubeService.fetchLikedVideos { fetchedVideos in
            self.allMedia.append(contentsOf: fetchedVideos)
            self.logger.debug("Vídeos curtidos carregados: \(fetchedVideos.count)")
        }
    }
    
    // MARK: - Feed
    
    func loadFeed() {
        allMedia.removeAll()
        
        Task {
            await loadTopAlbums()
            await loadTopArtist()
        }
        
        loadBooks()
        loadChannels()
        loadLikedVideos()
        
        allMedia.shuffle()
    }
    
    // MARK: - Filter
    
    func filter(category: MediaCategory) {
        media.removeAll()
        media = allMedia.filter { $0.category == category }
    }
}

////
////  MusicViewModel.swift
////  ribbons
////
////  Created by Jorge Samuel Silva Coelho on 05/08/25.
////
//
//import Foundation
//import MusicKit
//import HardcoverAPI
//import os
//import SwiftUI
//
//@MainActor
//class ExploreViewModel: ObservableObject {
//    @ObservedObject var authViewModel: AuthViewModel
//    @Published var hardcoverBooks: [BookQuery.Data.Me.User_book.Book] = []
//    @Published var allMedia: [MediaItem] = []
//    @Published var media: [MediaItem] = []
//    @Published var isLoading = true
//    
//    private let statsService = MusicStatsService()
//    let youtubeService: YoutubeViewModel
//    private let spotifyService = SpotifyManager.shared
//    private let userDefaultsMusicService = ConnectedServices.musicService
//    private let hardcoverService = HardcoverService.shared
//    
//    private let logger = Logger(subsystem: "com.ribbons.app", category: "ExploreViewModel")
//    
//    init(authViewModel: AuthViewModel) {
//        self.authViewModel = authViewModel
//        youtubeService = YoutubeViewModel(userId: authViewModel.userId ?? "")
//    }
//    
//    func saveAPIsInformations() async {
//        await fetchAllAPIsInformations()
//        await withTaskGroup(of: Void.self) { group in
//            for mediaItem in allMedia {
//                group.addTask {
//                    let interest = mediaItem.toInterest()
//                    let record = interest.toCKRecord()
//                    
//                    await withCheckedContinuation { continuation in
//                        CloudKitService.shared.save(record: record) { result in
//                            switch result {
//                            case .success:
//                                self.logger.debug("Interest salvo: \(interest.displayName)")
//                            case .failure(let error):
//                                self.logger.error("Erro ao salvar Interest: \(error.localizedDescription)")
//                            }
//                            continuation.resume()
//                        }
//                    }
//                }
//            }
//        }
//        print("All Media")
//        print(allMedia)
//        
//        isLoading = false
//    }
//    
//    func fetchAllAPIsInformations() async {
//        allMedia.removeAll()
//        
//        await withTaskGroup(of: Void.self) { group in
////            group.addTask { await self.loadTopArtist() }
////            group.addTask { await self.loadTopAlbums() }
//            group.addTask { await self.loadBooks() }
////            group.addTask { await self.loadChannels() }
////            group.addTask { await self.loadLikedVideos() }
//        }
//        
//        // É executado quando todas tasks acabarem
//        allMedia.shuffle()
//    }
//    
//    // MARK: - Apple Music
//    
//    func loadTopAlbumsFromAppleMusic() async {
//        do {
//            self.allMedia = try await statsService.fetchMostPlayedAlbums()
//        } catch {
//            logger.error("Erro ao buscar álbuns mais ouvidos: \(error.localizedDescription)")
//        }
//    }
//    
//    func loadTopArtistsFromAppleMusic() async {
//        do {
//            self.allMedia.append(contentsOf: try await statsService.fetchMostPlayedArtists())
//        } catch {
//            logger.error("Erro ao buscar artistas mais ouvidos: \(error.localizedDescription)")
//        }
//    }
//    
//    // MARK: - Spotify
//    
//    func loadTopAlbumsFromSpotify() async {
//        await spotifyService.getRefreshToken()
//        
//        Task {
//            do {
//                self.allMedia.append(contentsOf: try await spotifyService.fetchAlbums())
//                logger.debug("Top Albums do Spotify carregados com sucesso.")
//            } catch {
//                logger.error("Erro ao buscar álbuns do Spotify: \(error.localizedDescription)")
//                
//            }
//        }
//    }
//    
//    func loadTopArtistsFromSpotify() async {
//        await spotifyService.getRefreshToken()
//        
//        Task {
//            do {
//                let topArtists = try await spotifyService.fetchTopArtists()
//                self.allMedia.append(contentsOf: topArtists)
//                logger.debug("Top Artists do Spotify carregados com sucesso.")
//            } catch {
//                logger.error("Erro ao buscar artistas do Spotify: \(error.localizedDescription)")
//            }
//        }
//    }
//    
//    // MARK: - Unified
//    
//    func loadTopArtist() async {
//        let streamingService = UserDefaults.standard.musicService(forKey: userDefaultsMusicService)
//        
//        switch streamingService {
//        case .undefined:
//            logger.warning("Nenhum serviço de streaming selecionado para artistas.")
//        case .spotify:
//            logger.debug("Carregando artistas do Spotify…")
//            await loadTopArtistsFromSpotify()
//        case .appleMusic:
//            logger.debug("Carregando artistas do Apple Music…")
//            await loadTopArtistsFromAppleMusic()
//        }
//    }
//    
//    func loadTopAlbums() async {
//        let streamingService = UserDefaults.standard.musicService(forKey: userDefaultsMusicService)
//        
//        switch streamingService {
//        case .undefined:
//            logger.warning("Nenhum serviço de streaming selecionado para álbuns.")
//        case .spotify:
//            logger.debug("Carregando álbuns do Spotify…")
//            await loadTopAlbumsFromSpotify()
//        case .appleMusic:
//            logger.debug("Carregando álbuns do Apple Music…")
//            await loadTopAlbumsFromAppleMusic()
//        }
//    }
//    
//    // MARK: - Livros
//    func loadBooks() async {
//        await withCheckedContinuation { continuation in
//            print("entrou aqui")
//            HardcoverService.shared.apollo.fetch(query: BookQuery()) { [weak self] result in
//                DispatchQueue.main.async {
//                    switch result {
//                    case .success(let response):
//                        if let books = response.data?.me.first?.user_books.compactMap({ $0.book }) {
//                            self?.hardcoverBooks = books
//                            self?.allMedia.append(contentsOf: self?.hardcoverBooks.map { Book(from: $0) } ?? [])
//                            self?.logger.debug("Livros carregados: \(books.count)")
//                        }
//                    case .failure(let error):
//                        self?.logger.error("Erro ao carregar livros: \(error.localizedDescription)")
//                    }
//                    continuation.resume() // <- finaliza a espera
//                }
//            }
//        }
//    }
//    
//    // MARK: - Youtube
//    func loadChannels() async {
//        await withCheckedContinuation { continuation in
//            youtubeService.fetchAllSubscriptions { fetchedChannels in
//                self.allMedia.append(contentsOf: fetchedChannels)
//                self.logger.debug("Canais carregados: \(fetchedChannels.count)")
//                
//                continuation.resume() // ✅ finaliza a espera
//            }
//        }
//    }
//    
//    func loadLikedVideos() async {
//        await withCheckedContinuation { continuation in
//            
//            youtubeService.fetchLikedVideos { fetchedVideos in
//                self.allMedia.append(contentsOf: fetchedVideos)
//                self.logger.debug("Vídeos curtidos carregados: \(fetchedVideos.count)")
//                continuation.resume() // ✅ finaliza a espera
//            }
//        }
//    }
//    
//    // MARK: - Feed
//    
//    func loadFeed() {
//        allMedia.removeAll()
//        
//        Task {
//            await loadTopAlbums()
//            await loadTopArtist()
//            await loadBooks()
//            await loadChannels()
//            await loadLikedVideos()
//        }
//        
//        allMedia.shuffle()
//    }
//    
//    // MARK: - Filter
//    
//    func filter(category: MediaCategory) {
//        media.removeAll()
//        media = allMedia.filter { $0.category == category }
//    }
//}
