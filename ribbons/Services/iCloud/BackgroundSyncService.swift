//
//  BackgroundSyncService.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 10/09/25.
//

import Foundation
import CloudKit
import os

@MainActor
class BackgroundSyncService: ObservableObject {
    let userRepository = UserRepository.shared
    let interestRepository = InterestService.shared
    
    static let shared = BackgroundSyncService()
    
    var logger = Logger()
    
    func fetchAllAPIsInformations() async -> [MediaItem] {
        var allMedia: [MediaItem] = []
        
        await withTaskGroup(of: [MediaItem]?.self) { group in
            let defaults = UserDefaults.standard

            if defaults.hasPermission(for: .appleMusic) {
                group.addTask { await self.interestRepository.loadTopArtist() }
                group.addTask { await self.interestRepository.loadTopAlbums() }
            }
            if defaults.hasPermission(for: .hardcover) {
                group.addTask { await self.interestRepository.loadBooks() }
            }
            if defaults.hasPermission(for: .steam) {
                group.addTask { await self.interestRepository.loadGames() }
            }
            if defaults.hasPermission(for: .youtube) {
                group.addTask { await self.interestRepository.loadChannels() }
                group.addTask { await self.interestRepository.loadLikedVideos() }
            }

            for await result in group {
                if let items = result {
                    allMedia.append(contentsOf: items)
                }
            }
        }
        
        return allMedia.sorted(by: { $0.date > $1.date })
    }

    
    func addFromAPIS() async {
        let newInterests = await fetchAllAPIsInformations()
        
        self.logger.info("addFromAPIS() -> Encontrados \(newInterests.count) novos itens da API")

        await withCheckedContinuation { continuation in
            Task {
                saveNewInterests(newMedia: newInterests) { savedInterestRefs in
                    self.logger.info("addFromAPIS() -> Adicionados \(savedInterestRefs.count) novos interesses no banco")
                    
                }
                continuation.resume()
            }
        }
    }
    
    func syncWithAPIS() async {
        guard let _ = UserRepository.shared.currentUser else {
            logger.error("syncWithAPIS -> currentUser é nil, abortando")
            return
        }

        
        let newInterests = await updateAPIsInfo()
        self.logger.info("syncWithAPIS() -> Encontrados \(newInterests.count) itens da API")

        await withCheckedContinuation { continuation in
            Task {
                saveNewInterests(newMedia: newInterests) { savedInterestRefs in
                    self.logger.info("syncWithAPIS() -> \(savedInterestRefs.count) Interests salvos/atualizados")

                    continuation.resume()

                }
            }
        }
    }

    func updateAPIsInfo() async -> [MediaItem] {
        
        var newInterests: [MediaItem] = []
        let defaults = UserDefaults.standard
        
        await withTaskGroup(of: Void.self) { group in
            if defaults.hasPermission(for: .appleMusic) {
                group.addTask { await newInterests.append(contentsOf: self.interestRepository.loadLatestAlbums() ?? []) }
                group.addTask { await newInterests.append(contentsOf: self.interestRepository.loadLatestArtists() ?? []) }
            }
            
            if defaults.hasPermission(for: .hardcover) {
                group.addTask { await newInterests.append(contentsOf: self.interestRepository.loadBooks() ?? []) }
            }
            if defaults.hasPermission(for: .youtube) {
                group.addTask { await newInterests.append(contentsOf: self.interestRepository.loadChannels() ?? []) }
                group.addTask { await newInterests.append(contentsOf: self.interestRepository.loadLikedVideos() ?? []) }
            }
            if defaults.hasPermission(for: .steam) {
                group.addTask { await newInterests.append(contentsOf: self.interestRepository.loadLatestGames() ?? []) }
            }
        }
        
        return newInterests
    }
    
    func checkExistenceInDatabase(media: MediaItem, completion: @escaping (CKRecord?) -> Void) {
        guard let displayName = media.displayName else {
            completion(nil)
            return
        }
        
        guard let userRecord = userRepository.currentUser else {
            completion(nil)
            return
        }

        let predicate = NSPredicate(
            format: "displayName == %@ AND category == %@ AND user == %@",
            displayName,
            media.category.rawValue,
            CKRecord.Reference(recordID: userRecord.recordID, action: .none)
        )

        CloudKitService.shared.fetch(recordType: "Interest", predicate: predicate) { [weak self] result in
            switch result {
            case .success(let records):
                if let record = records.first {
                    self?.logger.info("checkExistenceInDatabase() -> Encontrado Interest: \(displayName)")
                    completion(record)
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
        var updatedCount = 0
        var createdCount = 0
        let group = DispatchGroup()
        
        guard let userRecord = userRepository.currentUser else {
            logger.error("saveNewInterests -> User não encontrado")
            completion([])
            return
        }

        for media in newMedia {
            group.enter()
            checkExistenceInDatabase(media: media) { existingRecord in
                if let existingRecord = existingRecord {
                    // REGISTRO EXISTENTE - apenas atualiza
                    CloudKitService.shared.update(recordID: existingRecord.recordID, modify: { record in
                        let currentCount = record["playCount"] as? Int ?? 0
                        record["playCount"] = currentCount + 1 as CKRecordValue
                    }) { result in
                        switch result {
                        case .success(_):
                            updatedCount += 1
                            self.logger.debug("Interest atualizado: \(media.displayName ?? "N/A")")
                        case .failure(let error):
                            self.logger.error("Erro ao atualizar Interest: \(error.localizedDescription)")
                        }
                        group.leave()
                    }
                } else {
                    // REGISTRO NOVO - cria e adiciona à lista
                    let interest = media.toInterest(owner: userRecord.recordID)
                    let record = interest.toCKRecord()
                    CloudKitService.shared.save(record: record) { result in
                        switch result {
                        case .success(let savedRecord):
                            let ref = CKRecord.Reference(recordID: savedRecord.recordID, action: .none)
                            savedReferences.append(ref)
                            createdCount += 1
                            self.logger.debug("Novo Interest criado: \(media.displayName ?? "N/A")")
                        case .failure(let error):
                            self.logger.error("Erro ao salvar Interest: \(error.localizedDescription)")
                        }
                        group.leave()
                    }
                }
            }
        }

        group.notify(queue: .main) {
            self.logger.info("saveNewInterests() -> \(createdCount) novos, \(updatedCount) atualizados, total de refs: \(savedReferences.count)")
            completion(savedReferences)
        }
    }
    
    func saveSingularInterest(media: MediaItem, completion: @escaping (Bool) -> Void) {
        guard let currentUser = userRepository.currentUser else {
            userRepository.ensureUser { result in
                if result != nil {
                    self.saveSingularInterest(media: media, completion: completion)
                } else {
                    completion(false)
                }
            }
            return
        }
        
        guard let displayName = media.displayName else {
            completion(false)
            return
        }
        
        let predicate = NSPredicate(
            format: "displayName == %@ AND category == %@ AND user == %@",
            displayName,
            media.category.rawValue,
            CKRecord.Reference(recordID: currentUser.recordID, action: .none)
        )
        
        CloudKitService.shared.fetch(recordType: "Interest", predicate: predicate) { result in
            switch result {
            case .success(let records):
                if let existingRecord = records.first {
                    let currentCount = existingRecord["playCount"] as? Int ?? 0
                    existingRecord["playCount"] = (currentCount + 1) as CKRecordValue
                    
                    CloudKitService.shared.save(record: existingRecord) { updateResult in
                        DispatchQueue.main.async {
                            switch updateResult {
                            case .success:
                                completion(true)
                            case .failure:
                                completion(false)
                            }
                        }
                    }
                } else {
                    let interest = media.toInterest(owner: currentUser.recordID)
                    let record = interest.toCKRecord()
                    
                    CloudKitService.shared.save(record: record) { saveResult in
                        DispatchQueue.main.async {
                            switch saveResult {
                            case .success:
                                completion(true)
                            case .failure:
                                completion(false)
                            }
                        }
                    }
                }
            case .failure:
                DispatchQueue.main.async {
                    completion(false)
                }
            }
        }
    }

    
    // MARK: Save new interests periodially
    
    func updateMusic() async -> [MediaItem] {
        
        var newInterests: [MediaItem] = []
        
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await newInterests.append(contentsOf: self.interestRepository.loadLatestAlbums() ?? []) }
            group.addTask { await newInterests.append(contentsOf: self.interestRepository.loadLatestArtists() ?? []) }
        }
        
        return newInterests
    }
    
    func updateBooks() async -> [MediaItem] {
        
        var newInterests: [MediaItem] = []
        
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await newInterests.append(contentsOf: self.interestRepository.loadBooks() ?? []) }
        }
        
        return newInterests
    }
    
    func updateGames() async -> [MediaItem] {
        print("vamooooo")

        var newInterests: [MediaItem] = []
        
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await newInterests.append(contentsOf: self.interestRepository.loadLatestGames() ?? []) }
        }
        
        return newInterests
    }
    
    func updateVideos() async -> [MediaItem] {
        
        var newInterests: [MediaItem] = []
        
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await newInterests.append(contentsOf: self.interestRepository.loadLikedVideos() ?? []) }
        }
        
        return newInterests
    }
    
    func updateChannels() async -> [MediaItem] {
        
        var newInterests: [MediaItem] = []
        
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await newInterests.append(contentsOf: self.interestRepository.loadChannels() ?? []) }
        }
        
        return newInterests
    }
    
    // MARK: Sync with APIs
    
    func syncMusic() async {
        guard let _ = UserRepository.shared.currentUser else {
            logger.error("syncMusic -> currentUser é nil, abortando")
            return
        }

        
        let newInterests = await updateMusic()
        self.logger.info("syncMusic() -> Encontradas \(newInterests.count) novas músicas")

        await withCheckedContinuation { continuation in
            Task {
                saveNewInterests(newMedia: newInterests) { savedInterestRefs in
                    self.logger.info("syncMusic() -> \(savedInterestRefs.count) Interests salvos/atualizados")

                    continuation.resume()

                }
            }
        }
    }
    
    func syncBooks() async {
        guard let _ = UserRepository.shared.currentUser else {
            logger.error("syncBooks -> currentUser é nil, abortando")
            return
        }

        
        let newInterests = await updateBooks()
        self.logger.info("syncBooks() -> Encontradas \(newInterests.count) novas músicas")

        await withCheckedContinuation { continuation in
            Task {
                saveNewInterests(newMedia: newInterests) { savedInterestRefs in
                    self.logger.info("syncBooks() -> \(savedInterestRefs.count) Interests salvos/atualizados")

                    continuation.resume()

                }
            }
        }
    }
    
    func syncGames() async {
        guard let _ = UserRepository.shared.currentUser else {
            logger.error("syncGames -> currentUser é nil, abortando")
            return
        }
        print("STEAM PORRA")
        
        let newInterests = await updateGames()
        self.logger.info("syncGames() -> Encontradas \(newInterests.count) novos jogos")

        await withCheckedContinuation { continuation in
            Task {
                saveNewInterests(newMedia: newInterests) { savedInterestRefs in
                    self.logger.info("syncGames() -> \(savedInterestRefs.count) Interests salvos/atualizados")

                    continuation.resume()

                }
            }
        }
    }
    
    func syncVideos() async {
        guard let _ = UserRepository.shared.currentUser else {
            logger.error("syncVideos -> currentUser é nil, abortando")
            return
        }

        
        let newInterests = await updateBooks()
        self.logger.info("syncVideos() -> Encontradas \(newInterests.count) novas músicas")

        await withCheckedContinuation { continuation in
            Task {
                saveNewInterests(newMedia: newInterests) { savedInterestRefs in
                    self.logger.info("syncVideos() -> \(savedInterestRefs.count) Interests salvos/atualizados")

                    continuation.resume()

                }
            }
        }
    }
    
    func syncChannels() async {
        guard let _ = UserRepository.shared.currentUser else {
            logger.error("syncChannel -> currentUser é nil, abortando")
            return
        }

        
        let newInterests = await updateBooks()
        self.logger.info("syncChannel() -> Encontradas \(newInterests.count) novas músicas")

        await withCheckedContinuation { continuation in
            Task {
                saveNewInterests(newMedia: newInterests) { savedInterestRefs in
                    self.logger.info("syncChannel() -> \(savedInterestRefs.count) Interests salvos/atualizados")

                    continuation.resume()

                }
            }
        }
    }
    
    

}
