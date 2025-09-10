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
    
    func fetchAllAPIsInformations() async {
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await self.interestRepository.loadTopArtist() }
            group.addTask { await self.interestRepository.loadTopAlbums() }
            group.addTask { await self.interestRepository.loadBooks() }
            group.addTask { await self.interestRepository.loadGames() }
            group.addTask { await self.interestRepository.loadChannels() }
            group.addTask { await self.interestRepository.loadLikedVideos() }
        }
    }

    
    // MARK: Save new interests periodially
    
    func addFromAPIS() async {
        await fetchAllAPIsInformations()
        let newInterests = interestRepository.allMedia
        
        self.logger.info("addFromAPIS() -> Encontrados \(newInterests.count) novos itens da API")

        await withCheckedContinuation { continuation in
            Task {
                saveNewInterests(newMedia: newInterests) { savedInterestRefs in
                    self.logger.info("addFromAPIS() -> Adicionados \(savedInterestRefs.count) novos interesses no banco")
                    continuation.resume()
                }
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
        
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await newInterests.append(contentsOf: self.interestRepository.loadLatestArtistsFromSpotify() ?? []) }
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
            CKRecord.Reference(recordID: userRecord.recordID, action: .deleteSelf)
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
        let group = DispatchGroup()
        
        guard let userRecord = userRepository.currentUser else {
            return
        }

        for media in newMedia {
            group.enter()
            checkExistenceInDatabase(media: media) { existingRecord in
                if let existingRecord = existingRecord {
                    CloudKitService.shared.update(recordID: existingRecord.recordID, modify: { record in
                        let currentCount = record["playCount"] as? Int ?? 0
                        record["playCount"] = currentCount + 1 as CKRecordValue
                        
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
                    let interest = media.toInterest(owner: userRecord.recordID)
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

}
