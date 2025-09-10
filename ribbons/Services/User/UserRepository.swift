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
    
    //retorna info de interesse
    func fetchInterestInfo(userRef: CKRecord.Reference, completion: @escaping (Interest?) -> Void) {
        let predicate = NSPredicate(format: "recordID == %@", userRef.recordID)
        CloudKitService.shared.fetch(recordType: "Interest", predicate: predicate) { [weak self] result
            in switch result
            { case .success(let records):
                if let record = records.first, let interest = Interest(record: record) {
                    completion(interest)
                    self?.log.info("info: fetchInterestInfo() -> transformou em Interest")
                }
                else {
                    self?.log.info("info: fetchInterestInfo() -> nao achou o interesse")
                    completion(nil)
                } case .failure(let error): self?.log.error("error: fetchUserInfo() -> \(error.localizedDescription)")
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
        guard let interests = user.interests else {
            completion([])
            return
        }
        
        var interestItems: [InterestItem] = []
        let group = DispatchGroup()
        
        for interest in interests {
            group.enter()
            let predicate = NSPredicate(format: "recordID == %@", interest.recordID)
            
            CloudKitService.shared.fetch(recordType: "Interest", predicate: predicate) { result in
                switch result {
                case .success(let interestRecords):
                    let items = interestRecords.compactMap { InterestItem(record: $0, user: user) }
                    interestItems.append(contentsOf: items)
                case .failure(let error):
                    self.log.error("error: fetchFriendInterest() -> \(error.localizedDescription)")
                }
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            completion(interestItems)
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

}
