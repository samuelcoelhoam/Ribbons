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
        let refreshed = await spotifyService.getRefreshToken()
        
        guard refreshed else {
            logger.error("Não foi possível atualizar o refresh token.")
            return
        }
        
            do {
                self.allMedia.append(contentsOf: try await spotifyService.fetchAlbums())
                logger.debug("Top Albums do Spotify carregados com sucesso.")
            } catch {
                logger.error("Erro ao buscar álbuns do Spotify: \(error.localizedDescription)")
               
            }
    }
    
    func loadTopArtistsFromSpotify() async {
        let refreshed = await spotifyService.getRefreshToken()
        
        guard refreshed else {
            logger.error("Não foi possível atualizar o refresh token.")
            return
        }
        
            do {
                let topArtists = try await spotifyService.fetchTopArtists()
                self.allMedia.append(contentsOf: topArtists)
                logger.debug("Top Artists do Spotify carregados com sucesso.")
            } catch {
                logger.error("Erro ao buscar artistas do Spotify: \(error.localizedDescription)")
            }
    }
    
    func loadLatestArtistsFromSpotify() async -> [MediaItem]? {
        let refreshed = await spotifyService.getRefreshToken()
        var media: [MediaItem] = []

        guard refreshed else {
            logger.error("Não foi possível atualizar o refresh token.")
            return nil
        }

        do {
            let latestTracks = try await spotifyService.fetchTracks()
            let latestArtists = latestTracks.compactMap { track -> ArtistData? in
                guard let artist = track.artist else { return nil }
                
                logger.debug("""
                    ArtistData carregado:
                    id: \(artist.id)
                    nome: \(artist.name)
                    imagem: \(artist.imageUrl ?? "nil")
                    gênero: \(artist.genre ?? "nil")
                    totalPlays: \(artist.totalPlays)
                """)

                return artist
            }

            media.append(contentsOf: latestArtists)
            logger.debug("Latest Artists do Spotify carregados com sucesso. Total: \(latestArtists.count)")
        } catch {
            logger.error("Erro ao buscar artistas do Spotify: \(error.localizedDescription)")
        }

        return media
    }

    
    func loadLatestAlbumsFromSpotify() async -> [MediaItem]?{
        let refreshed = await spotifyService.getRefreshToken()
        var media: [MediaItem] = []
        
        guard refreshed else {
            logger.error("Não foi possível atualizar o refresh token.")
            return nil
        }
        
        do {
            let latestTracks = try await spotifyService.fetchTracks()
            let latestAlbuns = latestTracks.compactMap {$0.album}
            media.append(contentsOf: latestAlbuns)
            logger.debug("Latest Albuns do Spotify carregados com sucesso.")
        } catch {
            logger.error("Erro ao buscar albuns do Spotify: \(error.localizedDescription)")
        }
        
        return media
        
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
    
    func loadLatestAlbums() async {
        let streamingService = UserDefaults.standard.musicService(forKey: userDefaultsMusicService)
        
        switch streamingService {
        case .undefined:
            logger.warning("Nenhum serviço de streaming selecionado para álbuns.")
        case .spotify:
            logger.debug("Carregando novos álbuns do Spotify…")
            let _ = await loadLatestAlbumsFromSpotify()
        case .appleMusic:
            logger.debug("Carregando novos álbuns do Apple Music…")
            let _ = await loadTopAlbumsFromAppleMusic()
        }
    }
    
    func loadLatestArtists() async {
        let streamingService = UserDefaults.standard.musicService(forKey: userDefaultsMusicService)
        
        switch streamingService {
        case .undefined:
            logger.warning("Nenhum serviço de streaming selecionado para álbuns.")
        case .spotify:
            logger.debug("Carregando novos artistas do Spotify…")
            let _ = await loadLatestArtistsFromSpotify()
        case .appleMusic:
            logger.debug("Carregando novos artistas do Apple Music…")
            await loadTopArtistsFromAppleMusic()
        }
    }
    
    // MARK: Jogos

    func loadGames() async {
        let steamService = SteamService()
        
        guard let data = KeychainHelper.shared.read(service: "steam", account: "userURL"),
                  let savedURL = String(data: data, encoding: .utf8) else {
                logger.warning("Nenhuma URL de perfil da Steam salva no Keychain.")
                return
            }
        
        do {
            let steamid = try await steamService.extractSteamID(from: savedURL)
            let games = try await steamService.fetchOwnedGames(for: steamid)
            let topGames = steamService.top3Games(from: games)
            
            let gameDataList = topGames.map { $0.toGameData() }
            self.allMedia.append(contentsOf: gameDataList)
            logger.debug("Top Games da Steam carregados com sucesso: \(gameDataList.count)")
        } catch {
            logger.error("Erro ao carregar jogos da Steam: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Livros / YouTube
    
    
    @MainActor
    func loadBooks() async {
        await withCheckedContinuation { continuation in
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
                    continuation.resume()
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
    
    @MainActor
    func loadLikedVideos() {
        youtubeService.fetchLikedVideos { fetchedVideos in
            self.allMedia.append(contentsOf: fetchedVideos)
            self.logger.debug("Vídeos curtidos carregados: \(fetchedVideos.count)")
        }
    }
    
    // MARK: - Feed
    
    @MainActor
    func loadFeed() {
        allMedia.removeAll()
        
        Task {
            await loadTopAlbums()
            await loadTopArtist()
            await loadBooks()
        }
    
        loadChannels()
        loadLikedVideos()
        
        allMedia.shuffle()
    }
}
