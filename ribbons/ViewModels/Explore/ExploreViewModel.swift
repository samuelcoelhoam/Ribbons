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
import CloudKit
import Combine

@MainActor
class ExploreViewModel: ObservableObject {

    @ObservedObject var authViewModel: AuthViewModel
    @Published var hardcoverBooks: [BookQuery.Data.Me.User_book.Book] = []
    @Published var allMedia: [MediaItem] = []
    @Published var media: [MediaItem] = []
    @Published var isLoading = true
    
    private let statsService = MusicStatsService()
    private let spotifyService = SpotifyManager.shared
    private let userDefaultsMusicService = ConnectedServices.musicService
    private let hardcoverService = HardcoverService.shared
    private let youtubeService = YoutubeService.shared
    
    private let logger = Logger(subsystem: "com.ribbons.app", category: "ExploreViewModel")
    @Published var userId: String

    init(authViewModel: AuthViewModel) {
        self.authViewModel = authViewModel
        let userId = UserRepository.shared.returnUserID() ?? ""
        self.userId = userId
    }


    
    
    func saveAPIsInformations() async {
        await fetchAllAPIsInformations()

        let newReferences = await saveInterests()

//         Se não salvou nada, não faz update no usuário
        guard !newReferences.isEmpty else {
            self.logger.debug("Nenhum Interest novo foi salvo, nada a atualizar no usuário.")
            isLoading = false
            return
        }

        let referencesToAdd = newReferences

        // Busca o usuário no CloudKit
        await saveInterestReferencesInUser(referencesToAdd: referencesToAdd)

        print("All Media:", allMedia)
        isLoading = false
    }
    
    func saveInterests() async -> [CKRecord.Reference] {
        var newReferences: [CKRecord.Reference] = []

        await withTaskGroup(of: CKRecord.Reference?.self) { group in
            print("AllMedia: \(allMedia)")
            for mediaItem in allMedia {
                group.addTask {
                    let interest = mediaItem.toInterest()
                    let record = interest.toCKRecord()

                    return await withCheckedContinuation { (continuation: CheckedContinuation<CKRecord.Reference?, Never>) in
                        CloudKitService.shared.save(record: record) { result in
                            switch result {
                            case .success(let savedRecord):
                                self.logger.debug("Interest salvo: \(interest.displayName)")
                                continuation.resume(
                                    returning: CKRecord.Reference(recordID: savedRecord.recordID, action: .none)
                                )
                            case .failure(let error):
                                self.logger.error("Erro ao salvar Interest: \(error.localizedDescription)")
                                continuation.resume(returning: nil)
                            }
                        }
                    }
                }
            }

            // Coleta as referências válidas
            for await reference in group {
                if let reference = reference {
                    newReferences.append(reference)
                }
            }
        }
        return newReferences
    }
        
    func saveInterestReferencesInUser(referencesToAdd: [CKRecord.Reference]) async {
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            print("entrou aq")
            CloudKitService.shared.fetch(
                recordType: "User",
                predicate: NSPredicate(format: "userId == %@", userId)
            ) { result in
                switch result {
                case .success(_):
                    let recordID = CKRecord.ID(recordName: self.userId)

                    CloudKitService.shared.update(recordID: recordID, modify: { record in
                        record["interests"] = referencesToAdd as CKRecordValue
                        
                    }) { result in
                        switch result {
                        case .success:
                            print("user atualizado com sucesso!")
                        case .failure(let error):
                            print("Erro ao salvar interesses do usuario: \(error)")
                        }
                        continuation.resume()

                    }
                    

                case .failure(let error):
                    self.logger.error("Erro ao buscar usuário: \(error.localizedDescription)")
                    continuation.resume()
                }
            }
        }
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
        
            do {
                self.allMedia.append(contentsOf: try await spotifyService.fetchAlbums())
                logger.debug("Top Albums do Spotify carregados com sucesso.")
            } catch {
                logger.error("Erro ao buscar álbuns do Spotify: \(error.localizedDescription)")
               
            }
        
    }
    
    func loadTopArtistsFromSpotify() async {
        await spotifyService.getRefreshToken()
        
            do {
                let topArtists = try await spotifyService.fetchTopArtists()
                self.allMedia.append(contentsOf: topArtists)
                logger.debug("Top Artists do Spotify carregados com sucesso.")
            } catch {
                logger.error("Erro ao buscar artistas do Spotify: \(error.localizedDescription)")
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
    
//    func loadBooks() {
//        HardcoverService.shared.apollo.fetch(query: BookQuery()) { [weak self] result in
//            DispatchQueue.main.async {
//                switch result {
//                case .success(let response):
//                    if let books = response.data?.me.first?.user_books.compactMap({ $0.book }) {
//                        self?.hardcoverBooks = books
//                        self?.allMedia.append(contentsOf: self?.hardcoverBooks.map { Book(from: $0) } ?? [])
//                        self?.logger.debug("Livros carregados: \(books.count)")
//                    }
//                case .failure(let error):
//                    self?.logger.error("Erro ao carregar livros: \(error.localizedDescription)")
//                }
//            }
//        }
//    }
    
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
            await loadBooks()
        }
    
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
