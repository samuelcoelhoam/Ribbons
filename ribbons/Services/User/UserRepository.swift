//
//  UserRepository.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 02/09/25.
//

import Foundation
import CloudKit
import os


class UserRepository: ObservableObject {
    @Published var currentUser: CKRecord? = nil
    @Published var currentUserID: String? = nil
    @Published var currentUserModel: User? = nil
    @Published var friends: [User] = []
    
    public var log = Logger()
    
    static let shared = UserRepository()
    
    init() {
        Task {
            returnUser { [weak self] record in
                guard let self = self, let userRecord = record else { return }
                
                self.currentUserID = self.returnUserID()
                self.currentUserModel = User(record: userRecord)
                self.fetchFriends(of: userRecord.recordID) { friends in
                    self.friends = friends
                    self.log.info("Friends carregados: \(friends.count)")
                }
            }
        }
    }

    
    func returnUserID() -> String? {
        if let userIdData = KeychainHelper.shared.read(service: "appleSignIn", account: "userId"),
           let userId = String(data: userIdData, encoding: .utf8) {
            return userId
        } else {
            return nil
        }
    }
    
    func returnUser(completion: @escaping (CKRecord?) -> Void) {
        if let userIdData = KeychainHelper.shared.read(service: "appleSignIn", account: "userId"),
           let userId = String(data: userIdData, encoding: .utf8) {
            
            let predicate = NSPredicate(format: "userId == %@", userId)
            CloudKitService.shared.fetch(
                recordType: "User",
                predicate: predicate
            ) { [weak self] result in
                switch result {
                case .success(let records):
                    if let record = records.first {
                        DispatchQueue.main.async {
                            self?.currentUser = record
                            completion(record)
                        }
                    } else {
                        self?.log.error("error: returnUser() -> usuario nao existe")
                        completion(nil)
                    }
                case .failure(let error):
                    self?.log.error("error: returnUser() -> \(error.localizedDescription)")
                    completion(nil)
                }
            }
        } else {
            completion(nil)
        }
    }
    
    //helper para garantir a existentencia do user
    func ensureUser(completion: @escaping (CKRecord?) -> Void) {
        if let currentUser {
            completion(currentUser)
            return
        }
        
        returnUser { record in
            completion(record)
        }
    }
    
    func refreshCurrentUser(completion: ((Bool) -> Void)? = nil) {
        returnUser { [weak self] record in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                if let userRecord = record {
                    self.currentUser = userRecord
                    self.currentUserID = self.returnUserID()
                    self.currentUserModel = User(record: userRecord)
                    
                    self.log.info("refreshCurrentUser() -> Usuário atualizado com sucesso")
                    completion?(true)
                } else {
                    self.log.error("refreshCurrentUser() -> Falha ao atualizar usuário (record nil)")
                    completion?(false)
                }
            }
        }
    }
    
    //retorna info de um usuário
    func fetchUserInfo(userRef: CKRecord.Reference, completion: @escaping (User?) -> Void) {
        let predicate = NSPredicate(format: "recordID == %@", userRef.recordID)
        CloudKitService.shared.fetch(recordType: "User", predicate: predicate) { [weak self] result
            in switch result
            { case .success(let records):
                if let record = records.first, let user = User(record: record) {
                    completion(user)
                    self?.log.info("info: fetchUserInfo() -> achou user \(user.name ?? "error na string")")
                }
                else {
                    self?.log.info("info: fetchUserInfo() -> nao achou o user")
                    completion(nil)
                } case .failure(let error): self?.log.error("error: fetchUserInfo() -> \(error.localizedDescription)")
                completion(nil)
            }
        }
    }
    
    
    

    func fetchInterestInfo(userRef: CKRecord.Reference, completion: @escaping (InterestItem?) -> Void) {
        let predicate = NSPredicate(format: "recordID == %@", userRef.recordID)
        
        CloudKitService.shared.fetch(recordType: "Interest", predicate: predicate) { [weak self] result in
            switch result {
            case .success(let records):
                if let record = records.first {
                    if let owner = record["owner"] as? CKRecord.Reference {
                        CloudKitService.shared.fetch(recordID: owner.recordID) { result in
                            switch result {
                            case .success(let record):
                                if let user = User(record: record) {
                                    let interest = InterestItem(record: record, user: user)
                                    completion(interest)
                                }
                            case .failure :
                                completion(nil)
                            }
                        }
                    } else {
                        completion(nil)
                    }
                } else {
                    self?.log.info("info: fetchInterestInfo() -> nao achou o interesse")
                    completion(nil)
                }
            case .failure(let error):
                self?.log.error("error: fetchUserInfo() -> \(error.localizedDescription)")
                completion(nil)
            }
        }
    }

    
    func fetchFriends(of userRecordID: CKRecord.ID, completion: @escaping ([User]) -> Void) {
        
        let predicate = NSPredicate(format: "recordID == %@", userRecordID)
        
        CloudKitService.shared.fetch(recordType: "User", predicate: predicate, resultsLimit: 1) { result in
            switch result {
            case .success(let records):
                guard let userRecord = records.first else {
                    completion([])
                    return
                }
                
                if let friendRefs = userRecord["friends"] as? [CKRecord.Reference] {
                    let friendIDs = friendRefs.map { $0.recordID }
                    
                    if friendIDs.isEmpty {
                        completion([])
                        return
                    }
                    
                    
                    let predicate = NSPredicate(format: "recordID IN %@", friendIDs)
                    CloudKitService.shared.fetch(recordType: "User", predicate: predicate, resultsLimit: friendIDs.count) { result in
                        switch result {
                        case .success(let friendRecords):
                            let friends = friendRecords.compactMap(User.init(record:))
                            self.friends = friends
                            completion(friends)
                        case .failure:
                            completion([])
                        }
                    }
                } else {
                    completion([])
                }
                
            case .failure:
                completion([])
            }
        }
    }
    func fetchFriendInterest(of user: User, completion: @escaping ([InterestItem]) -> Void) {
        let userRef = CKRecord.Reference(recordID: user.recordID, action: .deleteSelf)
        let predicate = NSPredicate(format: "user == %@", userRef)

        log.debug("fetchFriendInterest() -> Buscando Interests de \(user.name ?? "ERROR") com predicate: \(predicate)")

        CloudKitService.shared.fetch(recordType: "Interest", predicate: predicate) { [weak self] result in
            switch result {
            case .success(let interestRecords):
                self?.log.debug("fetchFriendInterest() -> Interests encontrados: \(interestRecords.count) para \(user.name ?? "ERROR" )")


                for record in interestRecords {
                    let recordID = record.recordID.recordName
                    let displayName = record["displayName"] as? String ?? "sem displayName"
                    self?.log.debug("fetchFriendInterest() -> Amigo: \(user.name ?? "ERROR"), Interest ID: \(recordID), Nome: \(displayName)")
                }

                let interestItems = interestRecords.compactMap { InterestItem(record: $0, user: user) }


                for item in interestItems {
                    self?.log.debug("fetchFriendInterest() -> Item criado -> Amigo: \(user.name ?? "ERROR"), Interest ID: \(item.id), Nome: \(item.displayName ?? "ERROR")")
                }

                self?.log.debug("fetchFriendInterest() -> InterestItems criados: \(interestItems.count)")

                completion(interestItems)

            case .failure(let error):
                self?.log.error("fetchFriendInterest() -> Erro ao buscar Interests de \(user.name ?? "ERROR"): \(error.localizedDescription)")
                completion([])
            }
        }
    }




    func fetchAllFriendsInterests(completion: @escaping ([InterestItem]) -> Void) {
        var allFriendsInterests: [InterestItem] = []
        let group = DispatchGroup()
        
        for friend in friends {
            group.enter()
            fetchFriendInterest(of: friend) { interests in
                let itemsWithOwner = interests.map { interest -> InterestItem in
                    var newInterest = interest
                    newInterest.owner = friend
                    return newInterest
                }
                allFriendsInterests.append(contentsOf: itemsWithOwner)
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            completion(allFriendsInterests)
        }
    }
    
    func fetchInterest(id: CKRecord.ID, completion: @escaping (InterestItem?) -> Void) {
        let predicate = NSPredicate(format: "recordID == %@", id as CVarArg)

        log.debug("fetchInterest() -> Buscando Interest diretamente com predicate: \(predicate)")

        CloudKitService.shared.fetch(recordType: "Interest", predicate: predicate) { [weak self] result in
            switch result {
            case .success(let interestRecords):
                self?.log.debug("fetchInterest() -> Interests encontrados: \(interestRecords.count)")

                guard let record = interestRecords.first else {
                    self?.log.debug("fetchInterest() -> Nenhum Interest encontrado")
                    completion(nil)
                    return
                }

                let recordID = record.recordID.recordName
                let displayName = record["displayName"] as? String ?? "sem displayName"
                self?.log.debug("fetchInterest() -> Interest ID: \(recordID), displayName: \(displayName)")

                let interest = InterestItem(record: record, user: nil)
                self?.log.debug("fetchInterest() -> InterestItem criado: \(interest?.displayName ?? "error")")

                completion(interest)

            case .failure(let error):
                self?.log.error("fetchInterest() -> Erro ao buscar Interest: \(error.localizedDescription)")
                completion(nil)
            }
        }
    }




    func fetchMyInterests(completion: @escaping ([InterestItem]) -> Void) {
        guard let currentUser = currentUser else {
            log.error("fetchMyInterests() -> currentUser não definido")
            completion([])
            return
        }

        let userRef = CKRecord.Reference(record: currentUser, action: .none)
        let predicate = NSPredicate(format: "user == %@", userRef)

        log.debug("fetchMyInterests() -> Buscando Interests diretamente com predicate: \(predicate)")

        CloudKitService.shared.fetch(recordType: "Interest", predicate: predicate) { [weak self] result in
            switch result {
            case .success(let interestRecords):
                self?.log.debug("fetchMyInterests() -> Interests encontrados: \(interestRecords.count)")

                // Logando os IDs + displayName de cada record
                for record in interestRecords {
                    let recordID = record.recordID.recordName
                    let displayName = record["displayName"] as? String ?? "sem displayName"
                    self?.log.debug("fetchMyInterests() -> Interest ID: \(recordID), displayName: \(displayName)")
                }

                guard let user = User(record: currentUser) else {
                    self?.log.error("fetchMyInterests() -> Falha ao criar User a partir do record atual")
                    completion([])
                    return
                }

                let interestItems = interestRecords.compactMap { InterestItem(record: $0, user: user) }
                self?.log.debug("fetchMyInterests() -> InterestItems criados: \(interestItems.count)")

                completion(interestItems)

            case .failure(let error):
                self?.log.error("fetchMyInterests() -> Erro ao buscar Interests: \(error.localizedDescription)")
                completion([])
            }
        }
    }
    
    func fetchMyMatches(completion: @escaping ([Match]) -> Void) {
        guard let currentUser = currentUser else {
            log.error("fetchMyMatches() -> currentUser não definido")
            completion([])
            return
        }

        let userRef = CKRecord.Reference(record: currentUser, action: .none)
        let predicate = NSPredicate(format: "users CONTAINS %@", userRef)

        CloudKitService.shared.fetch(recordType: "Match", predicate: predicate) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let matchRecords):
                let group = DispatchGroup()
                var matches: [Match] = []
                
                for record in matchRecords {
                    guard
                        let userRefs = record["users"] as? [CKRecord.Reference],
                        let interestRefs = record["interests"] as? [CKRecord.Reference]
                    else { continue }
                    
                    var fetchedUsers: [User] = []
                    var fetchedInterests: [InterestItem] = []
                    
                    group.enter()
                    self.findUsers(records: userRefs) { users in
                        fetchedUsers = users ?? []
                        group.leave()
                    }
                    
                    group.enter()
                    self.findInterest(records: interestRefs) { interests in
                        fetchedInterests = interests
                        group.leave()
                    }
                    
                    group.notify(queue: .main) {
                        if !fetchedUsers.isEmpty && !fetchedInterests.isEmpty {
                            matches.append(Match(users: fetchedUsers, interests: fetchedInterests))
                        }
                    }
                }
                
                group.notify(queue: .main) {
                    completion(matches)
                }
                
            case .failure(let error):
                self.log.error("fetchMyMatches() -> Erro: \(error.localizedDescription)")
                completion([])
            }
        }
    }


    
    func findWhichIsFriend(records: [CKRecord.Reference], completion: @escaping (User?) -> Void) {
        guard let currentUser = self.currentUser else {
            completion(nil)
            return
        }
        
        for user in records {
            if user.recordID != currentUser.recordID {
                fetchUserInfo(userRef: user) { result in
                    completion(result)
                }
                return
            }
        }
        
        completion(nil)
    }
    
    func findUsers(records: [CKRecord.Reference], completion: @escaping ([User]?) -> Void) {
        var users: [User] = []
        guard let currentUser = self.currentUser else {
            completion(nil)
            return
        }
        
        for user in records {
            if user.recordID != currentUser.recordID {
                fetchUserInfo(userRef: user) { result in
                    if let newUser = result {
                        users.append(newUser)
                    }
                }
            }
        }
        
        completion(users)
    }
    
    func findInterest(records: [CKRecord.Reference], completion: @escaping ([InterestItem]) -> Void) {
        guard let currentUser = self.currentUser else {
            completion([])
            return
        }
        
        var interests: [InterestItem] = []
        let group = DispatchGroup()
        
        for userRef in records {
            if userRef.recordID != currentUser.recordID {
                group.enter()
                fetchInterestInfo(userRef: userRef) { result in
                    if let interest = result {
                        interests.append(interest)
                    }
                    group.leave()
                }
            }
        }
        
        group.notify(queue: .main) {
            completion(interests)
        }
    }
        
        // MARK: - Deletar apenas interesses do usuário atual
        func deleteMyInterests(completion: @escaping (Bool) -> Void) {
            guard let currentUser = currentUser else {
                log.error("deleteMyInterests() -> currentUser não definido")
                completion(false)
                return
            }
            
            let userRef = CKRecord.Reference(record: currentUser, action: .none)
            let predicate = NSPredicate(format: "user == %@", userRef)
            
            CloudKitService.shared.deleteAll(recordType: "Interest", predicate: predicate) { [weak self] result in
                switch result {
                case .success(let deletedRecords):
                    self?.log.info("deleteMyInterests() -> Interesses deletados: \(deletedRecords.count)")
                    completion(true)
                case .failure(let error):
                    self?.log.error("deleteMyInterests() -> Erro: \(error.localizedDescription)")
                    completion(false)
                }
            }
        }
        
        // MARK: - Deletar apenas matches do usuário atual
        func deleteMyMatches(completion: @escaping (Bool) -> Void) {
            guard let currentUser = currentUser else {
                log.error("deleteMyMatches() -> currentUser não definido")
                completion(false)
                return
            }
            
            let userRef = CKRecord.Reference(record: currentUser, action: .none)
            let predicate = NSPredicate(format: "users CONTAINS %@", userRef)
            
            CloudKitService.shared.deleteAll(recordType: "Match", predicate: predicate) { [weak self] result in
                switch result {
                case .success(let deletedRecords):
                    self?.log.info("deleteMyMatches() -> Matches deletados: \(deletedRecords.count)")
                    completion(true)
                case .failure(let error):
                    self?.log.error("deleteMyMatches() -> Erro: \(error.localizedDescription)")
                    completion(false)
                }
            }
        }
        
        // MARK: - Apagar tudo
        func deleteAllMyData(completion: @escaping (Bool) -> Void) {
            let group = DispatchGroup()
            var success = true
            
            group.enter()
            deleteMyInterests { ok in
                if !ok { success = false }
                group.leave()
            }
            
            group.enter()
            deleteMyMatches { ok in
                if !ok { success = false }
                group.leave()
            }
            
            group.notify(queue: .main) {
                completion(success)
            }
        }
}

