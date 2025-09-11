//
//  InterestService.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 02/09/25.
//

import Foundation
import CloudKit
import os
import HardcoverAPI

@MainActor
class InterestService: ObservableObject {
    let userRepository = UserRepository.shared
    
    @Published var allMedia: [MediaItem] = []
    @Published var hardcoverBooks: [Bookish] = []
    
    private let statsService = MusicStatsService()
    private let spotifyService = SpotifyManager.shared
    private let userDefaultsMusicService = ConnectedServices.musicService
    private let hardcoverService = HardcoverService.shared
    private let youtubeService = YoutubeService.shared
    
    let logger = Logger()
    
    @Published var userId: String
    
    static let shared = InterestService()
    
    init() {
        let userId = UserRepository.shared.returnUserID() ?? ""
        self.userId = userId
    }
        
    // MARK: - Apple Music
    
    func loadTopAlbumsFromAppleMusic() async -> [MediaItem]? {
        do {
            let albums = try await statsService.fetchMostPlayedAlbums()
            logger.debug("Top Albums do Apple Music carregados: \(albums.count)")
            return albums
        } catch {
            logger.error("Erro ao buscar álbuns mais ouvidos: \(error.localizedDescription)")
            return nil
        }
    }
    
    func loadTopArtistsFromAppleMusic() async -> [MediaItem]? {
        do {
            let artists = try await statsService.fetchMostPlayedArtists()
            logger.debug("Top Artists do Apple Music carregados: \(artists.count)")
            return artists
        } catch {
            logger.error("Erro ao buscar artistas mais ouvidos: \(error.localizedDescription)")
            return nil
        }
    }
    
    // MARK: - Spotify
    
    func loadTopAlbumsFromSpotify() async -> [MediaItem]? {
        let refreshed = await spotifyService.getRefreshToken()
        guard refreshed else {
            logger.error("Não foi possível atualizar o refresh token.")
            return nil
        }
        do {
            let albums = try await spotifyService.fetchAlbums()
            logger.debug("Top Albums do Spotify carregados: \(albums.count)")
            return albums
        } catch {
            logger.error("Erro ao buscar álbuns do Spotify: \(error.localizedDescription)")
            return nil
        }
    }
    
    func loadTopArtistsFromSpotify() async -> [MediaItem]? {
        let refreshed = await spotifyService.getRefreshToken()
        guard refreshed else {
            logger.error("Não foi possível atualizar o refresh token.")
            return nil
        }
        do {
            let artists = try await spotifyService.fetchTopArtists()
            logger.debug("Top Artists do Spotify carregados: \(artists.count)")
            return artists
        } catch {
            logger.error("Erro ao buscar artistas do Spotify: \(error.localizedDescription)")
            return nil
        }
    }
    
    func loadLatestArtistsFromSpotify() async -> [MediaItem]? {
        let refreshed = await spotifyService.getRefreshToken()
        guard refreshed else {
            logger.error("Não foi possível atualizar o refresh token.")
            return nil
        }

        do {
            let latestTracks = try await spotifyService.fetchTracks()
            let latestArtists = latestTracks.compactMap { $0.artist }
            logger.debug("Latest Artists do Spotify carregados: \(latestArtists.count)")
            return latestArtists
        } catch {
            logger.error("Erro ao buscar artistas do Spotify: \(error.localizedDescription)")
            return nil
        }
    }

    func loadLatestAlbumsFromSpotify() async -> [MediaItem]? {
        let refreshed = await spotifyService.getRefreshToken()
        guard refreshed else {
            logger.error("Não foi possível atualizar o refresh token.")
            return nil
        }
        
        do {
            let latestTracks = try await spotifyService.fetchTracks()
            let latestAlbums = latestTracks.compactMap { $0.album }
            logger.debug("Latest Albums do Spotify carregados: \(latestAlbums.count)")
            return latestAlbums
        } catch {
            logger.error("Erro ao buscar álbuns do Spotify: \(error.localizedDescription)")
            return nil
        }
    }
    
    // MARK: - Unified
    
    func loadTopArtist() async -> [MediaItem]? {
        let streamingService = UserDefaults.standard.musicService(forKey: userDefaultsMusicService)
        
        switch streamingService {
        case .undefined:
            logger.warning("Nenhum serviço de streaming selecionado para artistas.")
            return nil
        case .spotify:
            logger.debug("Carregando artistas do Spotify…")
            return await loadTopArtistsFromSpotify()
        case .appleMusic:
            logger.debug("Carregando artistas do Apple Music…")
            return await loadTopArtistsFromAppleMusic()
        }
    }
    
    func loadTopAlbums() async -> [MediaItem]? {
        let streamingService = UserDefaults.standard.musicService(forKey: userDefaultsMusicService)
        
        switch streamingService {
        case .undefined:
            logger.warning("Nenhum serviço de streaming selecionado para álbuns.")
            return nil
        case .spotify:
            logger.debug("Carregando álbuns do Spotify…")
            return await loadTopAlbumsFromSpotify()
        case .appleMusic:
            logger.debug("Carregando álbuns do Apple Music…")
            return await loadTopAlbumsFromAppleMusic()
        }
    }
    
    func loadLatestAlbums() async -> [MediaItem]? {
        let streamingService = UserDefaults.standard.musicService(forKey: userDefaultsMusicService)
        
        switch streamingService {
        case .undefined:
            logger.warning("Nenhum serviço de streaming selecionado para álbuns.")
            return nil
        case .spotify:
            logger.debug("Carregando novos álbuns do Spotify…")
            return await loadLatestAlbumsFromSpotify()
        case .appleMusic:
            logger.debug("Carregando novos álbuns do Apple Music…")
            return await loadTopAlbumsFromAppleMusic()
        }
    }
    
    func loadLatestArtists() async -> [MediaItem]? {
        let streamingService = UserDefaults.standard.musicService(forKey: userDefaultsMusicService)
        
        switch streamingService {
        case .undefined:
            logger.warning("Nenhum serviço de streaming selecionado para artistas.")
            return nil
        case .spotify:
            logger.debug("Carregando novos artistas do Spotify…")
            return await loadLatestArtistsFromSpotify()
        case .appleMusic:
            logger.debug("Carregando novos artistas do Apple Music…")
            return await loadTopArtistsFromAppleMusic()
        }
    }
    
    // MARK: - Jogos

    func loadGames() async -> [MediaItem]? {
        let steamService = SteamService()
        
        guard let data = KeychainHelper.shared.read(service: "steam", account: "userURL"),
              let savedURL = String(data: data, encoding: .utf8) else {
            logger.warning("Nenhuma URL de perfil da Steam salva no Keychain.")
            return nil
        }
        
        do {
            let steamid = try await steamService.extractSteamID(from: savedURL)
            let games = try await steamService.fetchOwnedGames(for: steamid)
            let topGames = steamService.top3Games(from: games)
            let gameDataList = topGames.map { $0.toGameData() }
            logger.debug("Top Games da Steam carregados: \(gameDataList.count)")
            return gameDataList
        } catch {
            logger.error("Erro ao carregar jogos da Steam: \(error.localizedDescription)")
            return nil
        }
    }
    
    // MARK: - Livros / YouTube
    
    func loadBooks() async -> [MediaItem]? {
        await withCheckedContinuation { continuation in
            HardcoverService.shared.apollo.fetch(query: BookQuery()) { [weak self] result in
                switch result {
                case .success(let response):
                    if let books = response.data?.me.first?.user_books.compactMap({ $0.book }) {
                        self?.hardcoverBooks = books
                        let mediaBooks = books.map { Book(from: $0) }
                        self?.logger.debug("Livros carregados: \(books.count)")
                        continuation.resume(returning: mediaBooks)
                    } else {
                        continuation.resume(returning: nil)
                    }
                case .failure(let error):
                    self?.logger.error("Erro ao carregar livros: \(error.localizedDescription)")
                    continuation.resume(returning: nil)
                }
            }
        }
    }
    
    func loadChannels() async -> [MediaItem]? {
        await withCheckedContinuation { continuation in
            youtubeService.fetchAllSubscriptions { fetchedChannels in
                self.logger.debug("Canais carregados: \(fetchedChannels.count)")
                continuation.resume(returning: fetchedChannels)
            }
        }
    }
    
    func loadLikedVideos() async -> [MediaItem]? {
        await withCheckedContinuation { continuation in
            youtubeService.fetchLikedVideos { fetchedVideos in
                self.logger.debug("Vídeos curtidos carregados: \(fetchedVideos.count)")
                continuation.resume(returning: fetchedVideos)
            }
        }
    }
    
    // MARK: - Feed
    
    @MainActor
    func loadFeed() {
        allMedia.removeAll()
        
        Task {
            if let albums = await loadTopAlbums() {
                allMedia.append(contentsOf: albums)
            }
            if let artists = await loadTopArtist() {
                allMedia.append(contentsOf: artists)
            }
            if let books = await loadBooks() {
                allMedia.append(contentsOf: books)
            }
            if let games = await loadGames() {
                allMedia.append(contentsOf: games)
            }
            if let channels = await loadChannels() {
                allMedia.append(contentsOf: channels)
            }
            if let likedVideos = await loadLikedVideos() {
                allMedia.append(contentsOf: likedVideos)
            }
            
            allMedia.shuffle()
        }
    }
}
