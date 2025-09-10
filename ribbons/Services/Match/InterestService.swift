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
    
    // MARK: Save interest for the first time
    
    
    func saveAPIsInformations() async {
        let _ = await fetchAllAPIsInformations()

        let newReferences = await saveInterests()

        guard !newReferences.isEmpty else {
            self.logger.debug("Nenhum Interest novo foi salvo, nada a atualizar no usuário.")
            return
        }

        let referencesToAdd = newReferences

        await saveInterestReferencesInUser(referencesToAdd: referencesToAdd)

        print("All Media:", allMedia)
    }
    
    func saveInterests() async -> [CKRecord.Reference] {
        var newReferences: [CKRecord.Reference] = []

        await withTaskGroup(of: CKRecord.Reference?.self) { group in
            for mediaItem in allMedia {
                group.addTask {
                    let interest = mediaItem.toInterest()
                    let record = interest.toCKRecord()

                    return await withCheckedContinuation { continuation in

                        CloudKitService.shared.fetchIfExists(recordID: record.recordID) { existing in
                            if let existing = existing {
                                self.logger.debug("Interest já existe: \(interest.displayName)")
                                continuation.resume(
                                    returning: CKRecord.Reference(recordID: existing.recordID, action: .none)
                                )
                            } else {
                                CloudKitService.shared.save(record: record) { result in
                                    switch result {
                                    case .success(let savedRecord):
                                        self.logger.debug("Novo Interest salvo: \(interest.displayName)")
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
                }
            }

            for await reference in group {
                if let reference = reference {
                    newReferences.append(reference)
                }
            }
        }
        return newReferences
    }
        
    func saveInterestReferencesInUser(referencesToAdd: [CKRecord.Reference]) async {
        await withCheckedContinuation { continuation in
            CloudKitService.shared.fetch(
                recordType: "User",
                predicate: NSPredicate(format: "userId == %@", userId)
            ) { result in
                switch result {
                case .success(let records):
                    if let userRecord = records.first {
                        CloudKitService.shared.update(recordID: userRecord.recordID, modify: { record in
                            var currentRefs = record["interests"] as? [CKRecord.Reference] ?? []
                            currentRefs.append(contentsOf: referencesToAdd)
                            record["interests"] = currentRefs as CKRecordValue
                        }) { result in
                            switch result {
                            case .success: print("User atualizado com sucesso!")
                            case .failure(let error): print("Erro ao salvar interesses: \(error)")
                            }
                            continuation.resume()
                        }
                    }

                case .failure(let error):
                    print("Erro ao buscar usuário: \(error)")
                    continuation.resume()
                }
            }
        }
    }
    
    func fetchAllAPIsInformations() async -> [MediaItem]{
        allMedia.removeAll()
        
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await self.loadTopArtist() }
            group.addTask { await self.loadTopAlbums() }
            group.addTask { await self.loadBooks() }
            group.addTask { await self.loadGames() }
            group.addTask { await self.loadChannels() }
            group.addTask { await self.loadLikedVideos() }
        }
        
        return allMedia
    }
    
    // MARK: Save new interests periodially
    
    func addFromAPIS() async {
        
        let newInterests = await fetchAllAPIsInformations()
        self.logger.info("addFromAPIS() -> Encontrados \(newInterests.count) novos itens da API")
        

        await withCheckedContinuation { continuation in
            Task {
                saveNewInterests(newMedia: newInterests) { savedInterestRefs in
                    self.logger.info("addFromAPIS() -> Adicionados \(savedInterestRefs.count) novos interesses no banco")
                    

                    Task {
                        await  self.saveNewUserInterest(refs: savedInterestRefs) { savedUserInterestRefs in
                            self.logger.info("addFromAPIS() -> Criados \(savedUserInterestRefs.count) UserInterests para o usuário atual")
                            continuation.resume()
                        }
                    }
                }
            }
        }
    }
    
    func syncWithAPIS() async {
        let newInterests = await updateAPIsInfo()
        self.logger.info("syncWithAPIS() -> Encontrados \(newInterests.count) itens da API")

        await withCheckedContinuation { continuation in
            Task {
                saveNewInterests(newMedia: newInterests) { savedInterestRefs in
                    self.logger.info("syncWithAPIS() -> \(savedInterestRefs.count) Interests salvos/atualizados")

                    Task {
                        await self.saveNewUserInterest(refs: savedInterestRefs) { savedUserInterestRefs in
                            self.logger.info("syncWithAPIS() -> \(savedUserInterestRefs.count) UserInterests salvos/atualizados")
                            continuation.resume()
                        }
                    }
                }
            }
        }
    }



    func updateAPIsInfo() async -> [MediaItem] {
        
        var newInterests: [MediaItem] = []
        
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await newInterests.append(contentsOf: self.loadLatestArtistsFromSpotify() ?? []) }
        }
        
        return newInterests
    }
    
    func checkExistenceInDatabase(media: MediaItem, completion: @escaping (CKRecord?) -> Void) {
        guard let displayName = media.displayName else {
            completion(nil)
            return
        }

        let predicate = NSPredicate(
            format: "displayName == %@ AND category == %@",
            displayName,
            media.category.rawValue
        )

        CloudKitService.shared.fetch(recordType: "Interest", predicate: predicate) { [weak self] result in
            switch result {
            case .success(let records):
                if let record = records.first {
                    self?.logger.info("checkExistenceInDatabase() -> Encontrado Interest: \(displayName)")
                    completion(record) // retorna o CKRecord achado
                } else {
                    self?.logger.info("checkExistenceInDatabase() -> Não encontrado Interest: \(displayName)")
                    completion(nil)
                }
            case .failure(let error):
                self?.logger.error("checkExistenceInDatabase() -> Erro: \(error.localizedDescription)")
                completion(nil)
            }
        }
    }

    
    func saveNewInterests(newMedia: [MediaItem], completion: @escaping ([CKRecord.Reference]) -> Void) {
        var savedReferences: [CKRecord.Reference] = []
        let group = DispatchGroup()

        for media in newMedia {
            group.enter()
            checkExistenceInDatabase(media: media) { existingRecord in
                if let existingRecord = existingRecord {
                    CloudKitService.shared.update(recordID: existingRecord.recordID, modify: { record in
                        let currentCount = record["PlayCount"] as? Int ?? 0
                        record["PlayCount"] = currentCount + 1 as CKRecordValue
                        
                    }) { result in
                        switch result {
                        case .success(let updatedRecord):
                            let ref = CKRecord.Reference(recordID: updatedRecord.recordID, action: .none)
                            savedReferences.append(ref)
                        case .failure(let error):
                            self.logger.error("Erro ao atualizar Interest: \(error.localizedDescription)")
                        }
                        group.leave()
                    }
                } else {
                    self.logger.debug("DEBUG URL saveNewInterests: a nmedia tem \(media.imageURL ?? "ERROR ")")
                    let interest = media.toInterest()
                    self.logger.debug("DEBUG URL saveNewInterests: o interest tem \(interest.imageURL ?? "ERROR ")")
                    let record = interest.toCKRecord()
                    CloudKitService.shared.save(record: record) { result in
                        switch result {
                        case .success(let savedRecord):
                            let ref = CKRecord.Reference(recordID: savedRecord.recordID, action: .none)
                            savedReferences.append(ref)
                        case .failure(let error):
                            self.logger.error("Erro ao salvar Interest: \(error.localizedDescription)")
                        }
                        group.leave()
                    }
                }
            }
        }

        group.notify(queue: .main) {
            completion(savedReferences)
        }
    }

    
    func checkUserInterestExistence(mediaRef: CKRecord.Reference, completion: @escaping (CKRecord?) -> Void) {
        guard let currentUser = userRepository.currentUser else {
            logger.error("checkUserInterestExistence() -> currentUser não definido")
            completion(nil)
            return
        }

        let predicate = NSPredicate(
            format: "user == %@ AND interest == %@",
            CKRecord.Reference(record: currentUser, action: .deleteSelf),
            mediaRef
        )

        CloudKitService.shared.fetch(recordType: "UserInterest", predicate: predicate) { [weak self] result in
            switch result {
            case .success(let records):
                if let record = records.first {
                    self?.logger.info("checkUserInterestExistence() -> UserInterest encontrado \(record.recordID.recordName)")
                    completion(record)
                } else {
                    completion(nil)
                }
            case .failure(let error):
                self?.logger.error("checkUserInterestExistence() -> Erro: \(error.localizedDescription)")
                completion(nil)
            }
        }
    }

    
    func saveNewUserInterest(refs: [CKRecord.Reference], completion: @escaping ([CKRecord.Reference]) -> Void) async {
        guard let currentUser = userRepository.currentUser else {
            logger.error("saveNewUserInterest() -> currentUser não definido")
            completion([])
            return
        }
        
        var savedReferences: [CKRecord.Reference] = []
        let userRef = CKRecord.Reference(record: currentUser, action: .deleteSelf)
        let group = DispatchGroup()
        
        for mediaRef in refs {
            group.enter()
            
            checkUserInterestExistence(mediaRef: mediaRef) { exists in
                if !(exists != nil) {
                    let newRecord = CKRecord(recordType: "UserInterest")
                    newRecord["user"] = userRef
                    newRecord["interest"] = mediaRef
                    newRecord["date"] = Date.now
                    newRecord["playCount"] = 1
                    
                    CloudKitService.shared.save(record: newRecord) { result in
                        switch result {
                        case .success(let savedRecord):
                            let ref = CKRecord.Reference(recordID: savedRecord.recordID, action: .none)
                            savedReferences.append(ref)
                            self.logger.info("Novo UserInterest salvo: \(mediaRef.recordID.recordName)")
                        case .failure(let error):
                            self.logger.error("Erro ao salvar UserInterest: \(error.localizedDescription)")
                        }
                        group.leave()
                    }
                } else {
                    self.logger.info("UserInterest já existe: \(mediaRef.recordID.recordName)")
                    group.leave()
                }
            }
        }
        
        group.notify(queue: .main) {
            completion(savedReferences)
        }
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
