//
//  MatchService.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 02/09/25.
//

import Foundation
import CloudKit
import os
import UserNotifications

@MainActor
class MatchService: ObservableObject {
    let userRepository = UserRepository.shared
    
    let database = CloudKitService.shared
    @Published var matches: [Match] = []
    var matchMaker = SimilarityManager()
    let logger = Logger()
    
    static let shared = MatchService()
    
    // checar se existe um match desses no database -> utilizado na hora de salvar, pois evita espaço desnecessário
    func checkMatchExistenceInDatabase(match: Match, completion: @escaping (CKRecord?) -> Void) {
        guard let _ = match.interests.first else {
            completion(nil)
            return
        }
        
        guard let user = userRepository.currentUser else {
            completion(nil)
            return
        }
        
        guard let friend = match.users.last else {
            completion(nil)
            return
        }
        
        let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)
        let friendRef = CKRecord.Reference(recordID: friend.recordID, action: .none)
        
        let interestRefs = match.interests.map { interest in
            CKRecord.Reference(recordID: interest.recordID, action: .none)
        }
        
        guard let interestRef = interestRefs.first else {
            completion(nil)
            return
        }
        
        
        let predicate = NSPredicate(
            format: "users CONTAINS %@ AND users CONTAINS %@ AND interests CONTAINS %@",
            userRef,
            friendRef,
            interestRef
        )
        
        CloudKitService.shared.fetch(recordType: "Match", predicate: predicate) { [weak self] result in
            switch result {
            case .success(let records):
                if let record = records.first {
                    self?.logger.info("checkMatchExistenceInDatabase() -> Encontrado")
                    completion(record)
                } else {
                    self?.logger.info("checkMatchExistenceInDatabase() -> Não encontrado")
                    completion(nil)
                }
            case .failure(let error):
                self?.logger.error("checkMatchExistenceInDatabase() -> Erro: \(error.localizedDescription)")
                completion(nil)
            }
        }
    }
    
    //salva novos matches a partir de uma array de matches
    func saveNewMatches(matches: [Match], completion: @escaping ([CKRecord.Reference]) -> Void) {
        var savedReferences: [CKRecord.Reference] = []
        let group = DispatchGroup()
        
        guard let _ = userRepository.currentUser else {
            return
        }
        
        for match in matches {
            group.enter()
            
            checkMatchExistenceInDatabase(match: match) { existingRecord in
                if existingRecord == nil {
                    let newMatch = match.toCKRecord()
                    CloudKitService.shared.save(record: newMatch) { result in
                        switch result {
                        case .success(let savedRecord):
                            let ref = CKRecord.Reference(recordID: savedRecord.recordID, action: .none)
                            savedReferences.append(ref)
                        case .failure(let error):
                            self.logger.error("Erro ao salvar Match: \(error.localizedDescription)")
                        }
                        group.leave()
                    }
                } else {
                    group.leave()
                }
            }
        }
        
        group.notify(queue: .main) {
            completion(savedReferences)
        }
    }
    
    //encontra matches entre os interesses do __usuario__ e dos seus __amigos__
    func findMatches(completion: @escaping ([Match]) -> Void) {
        if let user = userRepository.currentUserModel {
            userRepository.fetchInterest(of: user) { myInterests in
                self.userRepository.fetchAllFriendsInterests { friendsInterests in
                    let foundMatches = self.matchMaker.findMatches(myRecords: myInterests,
                                                                   friendRecords: friendsInterests)
                    
                    self.matches = foundMatches
                    
                    self.saveNewMatches(matches: foundMatches) { savedRefs in
                        self.logger.info("findMatches() -> \(savedRefs.count) matches novos salvos no banco.")
                        completion(foundMatches)
                    }
                }
            }
        } else {
            completion([])
        }
    }
    
    //monta a notificação depois de encontrar novos matches -> utilizado no background mode
    private func sendLocalNotification(newMatchesCount: Int) {
        guard newMatchesCount > 0 else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "New Matches!"
        content.body = "You have \(newMatchesCount) new matches 🎉"
        content.sound = .default
        
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                self.logger.error("Erro ao enviar notificação local: \(error.localizedDescription)")
            }
        }
    }
    
    //envia a notificação
    func findMatchesAndNotify() {
        
        if let user = userRepository.currentUserModel {
            userRepository.fetchInterest(of: user) { myInterests in
                self.userRepository.fetchAllFriendsInterests { friendsInterests in
                    self.matches = self.matchMaker.findMatches(myRecords: myInterests,
                                                               friendRecords: friendsInterests)
                    
                    self.saveNewMatches(matches: self.matches) { savedRefs in
                        let newCount = savedRefs.count
                        self.logger.info("findMatches() -> \(newCount) matches novos salvos no banco.")
                        
                        self.sendLocalNotification(newMatchesCount: newCount)
                    }
                }
            }
        }
    }
    
    //busca todos os matches de um usuario
    func fetchAllMatches(completion: @escaping (Result<[CKRecord], Error>) -> Void) {
        guard let user = userRepository.currentUser else {
            completion(.success([]))
            return
        }
        
        let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)
        let predicate = NSPredicate(format: "users CONTAINS %@", userRef)
        
        CloudKitService.shared.fetch(recordType: "Match", predicate: predicate, resultsLimit: 200) { result in
            completion(result)
        }
    }
    
    //busca matches baseados em um interesse
    func fetchMatches(withInterest interest: CKRecord.ID,
                      completion: @escaping (Result<[CKRecord], Error>) -> Void) {
        
        let interestRef = CKRecord.Reference(recordID: interest, action: .none)
        let predicate = NSPredicate(format: "interests CONTAINS %@", interestRef)
        
        CloudKitService.shared.fetch(recordType: "Match", predicate: predicate, resultsLimit: 200) { result in
            completion(result)
        }
    }
    
    
    func fetchMatches(withUser user: CKRecord.ID, completion: @escaping (Result<[CKRecord], Error>) -> Void) {
        
            let userRef = CKRecord.Reference(recordID: user, action: .none)
            let predicate = NSPredicate(format: "users CONTAINS %@", userRef)
            
            CloudKitService.shared.fetchAll(recordType: "Match", predicate: predicate) { result in
                completion(result)
            }
    }
    
    
    //busca matches baseados em um amigo (Record)
    func fetchMatches(withFriend user: CKRecord.ID,
                      completion: @escaping (Result<[CKRecord], Error>) -> Void) {
        if let currentUser = userRepository.currentUser?.recordID {
            let friendRef = CKRecord.Reference(recordID: user, action: .none)
            let userRef = CKRecord.Reference(recordID: currentUser, action: .none)
            let predicate = NSPredicate(format: "users CONTAINS %@ AND users CONTAINS %@", friendRef, userRef)
            
            CloudKitService.shared.fetch(recordType: "Match", predicate: predicate, resultsLimit: 200) { result in
                completion(result)
            }
        }
    }
    
    //busca macthes baseados em um amigo (Model)
    func fetchDualMatchesAsModel(friend: User, completion: @escaping (Result<[Match], Error>) -> Void) {
        guard let user = userRepository.currentUser else {
            completion(.success([]))
            return
        }
        
        let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)
        let friendRef = CKRecord.Reference(recordID: friend.recordID, action: .none)
        let predicate = NSPredicate(format: "users CONTAINS %@ AND users CONTAINS %@", userRef, friendRef)
        
        CloudKitService.shared.fetch(recordType: "Match", predicate: predicate, resultsLimit: 200) { result in
            switch result {
            case .success(let records):
                var matches: [Match] = []
                let outerGroup = DispatchGroup()
                
                for record in records {
                    guard let userRefs = record["users"] as? [CKRecord.Reference],
                          let interestRefs = record["interests"] as? [CKRecord.Reference] else {
                        continue
                    }
                    
                    outerGroup.enter()
                    
                    var users: [User] = []
                    var interests: [InterestItem] = []
                    let innerGroup = DispatchGroup()
                    
                    for ref in userRefs {
                        innerGroup.enter()
                        self.userRepository.fetchUserInfo(userRef: ref) { user in
                            if let user = user {
                                users.append(user)
                            }
                            innerGroup.leave()
                        }
                    }
                    
                    for ref in interestRefs {
                        innerGroup.enter()
                        self.userRepository.fetchInterest(id: ref.recordID) { interest in
                            if let interest = interest {
                                interests.append(interest)
                            }
                            innerGroup.leave()
                        }
                    }
                    
                    innerGroup.notify(queue: .main) {
                        let match = Match(users: users, interests: interests)
                        matches.append(match)
                        outerGroup.leave()
                    }
                }
                
                outerGroup.notify(queue: .main) {
                    completion(.success(matches))
                }
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    
    //deleta matches com um amigo -> para quando bloquearmos
    func deleteMatch(withFriend user: CKRecord.ID,
                     completion: @escaping (Result<[CKRecord], Error>) -> Void) {
        
    
        var matches : [CKRecord] = []
        
        fetchMatches(withFriend: user) { result in
            switch result {
            case .success(let records):
                matches = records
            case .failure(_):
                self.logger.error("deleteMatch() -> erro no fetch dos interesses")
            }
        }
        
        for match in matches {
            database.delete(recordID: match.recordID) { result in
                switch result {
                case .success(_):
                    self.logger.info("deleteMatch() -> success")
                case .failure(_):
                    self.logger.error("deleteMatch() -> failure")
                }
            }
        }
    }
    
    
    //deleta matches com um interesse especifico -> utilizado para desconectar de plataformas
    func deleteMatches(withInterest interest: CKRecord.ID, completion: @escaping (Bool) -> Void) {
        fetchMatches(withInterest: interest) { result in
            switch result {
            case .success(let records):
                guard !records.isEmpty else {
                    self.logger.info("deleteMatches(withInterest:) -> Nenhum match para apagar")
                    completion(true)
                    return
                }

                let group = DispatchGroup()
                var success = true

                for record in records {
                    group.enter()
                    self.database.delete(recordID: record.recordID) { deleteResult in
                        switch deleteResult {
                        case .success:
                            self.logger.info("deleteMatches(withInterest:) -> Match apagado \(record.recordID.recordName)")
                        case .failure(let error):
                            self.logger.error("deleteMatches(withInterest:) -> Erro: \(error.localizedDescription)")
                            success = false
                        }
                        group.leave()
                    }
                }

                group.notify(queue: .main) {
                    completion(success)
                }

            case .failure(let error):
                self.logger.error("deleteMatches(withInterest:) -> Falha ao buscar matches: \(error.localizedDescription)")
                completion(false)
            }
        }
    }
    
    func deleteMatch(withInterest interest: CKRecord, completion: @escaping (Result<[CKRecord], Error>) -> Void) {
        var interests : [CKRecord] = []
        
        fetchMatches(withInterest: interest.recordID) {
            result in switch result {
            case .success(let records): interests = records case .failure(_): self.logger.error("deleteMatch() -> erro no fetch dos interesses")
            }
        }
        
        for interest in interests {
            database.delete(recordID: interest.recordID) { result in
                switch result {
                case .success(_):
                    self.logger.info("deleteMatch() -> success")
                case .failure(_):
                    self.logger.error("deleteMatch() -> failure")
                }
            }
        }
    }

    
    func deleteMatch(match: Match, completion: @escaping (Result<Void, Error>) -> Void) {
        checkMatchExistenceInDatabase(match: match) { existingRecord in
            if let record = existingRecord {
                self.database.delete(recordID: record.recordID) { result in
                    switch result {
                    case .success(_):
                        self.logger.info("deleteMatch(match:) -> sucesso ao deletar \(record.recordID.recordName)")
                        completion(.success(()))
                    case .failure(let error):
                        self.logger.error("deleteMatch(match:) -> erro: \(error.localizedDescription)")
                        completion(.failure(error))
                    }
                }
            } else {
                self.logger.warning("deleteMatch(match:) -> Match não encontrado no banco")
                completion(.failure(NSError(domain: "MatchService", code: 404, userInfo: [NSLocalizedDescriptionKey: "Match não encontrado"])))
            }
        }
    }

    
    //buscar como notificacao
    func fetchMatchesAsNotification(completion: @escaping (Result<[MatchNotification], Error>) -> Void) {
        guard let user = userRepository.currentUserModel else {
            completion(.success([]))
            return
        }
        
        fetchMatchesAsModel { result in
            switch result {
            case .success(let matches):
                self.logger.debug("fetchMatchesAsNotification() -> Recebidos \(matches.count) matches convertidos em notificações")

                let notificationables = matches.compactMap { match -> MatchNotification? in
                    if let friend = match.users.friend(of: user) {
                        self.logger.debug("fetchMatchesAsNotification() -> Criado MatchNotification: friend=\(friend.name ?? "nil"), interests=\(match.interests.map { $0.displayName ?? "veio vazio" }.joined(separator: ", "))")

                        return MatchNotification(category: .match, match: match, friend: friend)
                        
                    } else {
                        return nil
                    }
                }
                completion(.success(notificationables))
                
            case .failure(let failure):
                self.logger.error("fetchMatchesAsNotification() -> erro no fetch dos interesses: \(failure.localizedDescription)")
                completion(.failure(failure))
            }
        }
    }


    //buscar como modelo
    func fetchMatchesAsModel(completion: @escaping (Result<[Match], Error>) -> Void) {
        guard let user = userRepository.currentUser else {
            completion(.success([]))
            return
        }
        
        let userRef = CKRecord.Reference(recordID: user.recordID, action: .none)
        let predicate = NSPredicate(format: "users CONTAINS %@", userRef)
        
        CloudKitService.shared.fetch(recordType: "Match", predicate: predicate, resultsLimit: 200) { result in
            switch result {
            case .success(let records):
                var matches: [Match] = []
                let outerGroup = DispatchGroup()
                
                for record in records {
                    guard let userRefs = record["users"] as? [CKRecord.Reference],
                          let interestRefs = record["interests"] as? [CKRecord.Reference] else {
                        continue
                    }
                    
                    outerGroup.enter()
                    
                    var users: [User] = []
                    var interests: [InterestItem] = []
                    let innerGroup = DispatchGroup()
                    
                    for ref in userRefs {
                        innerGroup.enter()
                        self.userRepository.fetchUserInfo(userRef: ref) { user in
                            if let user = user {
                                users.append(user)
                            }
                            innerGroup.leave()
                        }
                    }
                    
                    for ref in interestRefs {
                        innerGroup.enter()
                        self.userRepository.fetchInterest(id: ref.recordID) { interest in
                            if let interest = interest {
                                interests.append(interest)
                            }
                            innerGroup.leave()
                        }
                    }
                    
                    innerGroup.notify(queue: .main) {
                        self.logger.debug("fetchMatchesAsModel() -> Record \(record.recordID.recordName) com \(userRefs.count) users e \(interestRefs.count) interests")
                        
                        self.logger.debug("fetchMatchesAsModel() -> Match criado com \(users.count) users [\(users.map { $0.name ?? "nil" }.joined(separator: ", "))] e \(interests.count) interests [\(interests.map { $0.displayName ?? "vazio" }.joined(separator: ", "))]")
                        
                        let match = Match(
                            id: record.recordID.recordName,
                            users: users,
                            interests: interests,
                            createdAt: record.creationDate ?? Date.now
                        )
                        matches.append(match)
                        outerGroup.leave()
                    }
                }
                
                outerGroup.notify(queue: .main) {
                    completion(.success(matches))
                }
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

}

