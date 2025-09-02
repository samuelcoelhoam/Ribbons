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
    @Published var friends: [User] = []
    
    public var log = Logger()
    
    static let shared = UserRepository()
    
    init() {
        Task {
            returnUser { _ in }
            
            
            if let user = currentUser {
                fetchFriends(of: user.recordID) { result in }
                print("amigos no init: \(self.friends))")
            }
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
        
        if let interests = user.interests {
            for interest in interests {
                let predicate = NSPredicate(format: "recordID == %@", interest.recordID)
                
                CloudKitService.shared.fetch(recordType: "Interest", predicate: predicate) { result in
                    switch result {
                    case .success(let interestRecord):
                        let newInterest = interestRecord.compactMap { record in
                            InterestItem(record: record, user: user)
                        }
                        completion(newInterest)
                        
                    case .failure(let error):
                        self.log.error("error: fetchFriendInterest() -> \(error.localizedDescription)")
                    }
                }
            }
        }
    }
    
    func mockPrintOfFriendsInterests() {
        
        print("chegou aqui")
        print("amigos: \(self.friends)")
        
        if let friend = self.friends.first {
            print("interesses do \(friend.name ?? "??"): \(String(describing: friend.interests))")

            fetchFriendInterest(of: friend) { result in
                
                for interest in result {
                    print("new interest: \(interest.displayName ?? "error fetching") - owner: \(interest.user.name ?? "unknown")")
                }
                
                
            }
        }
        
        print("chegou aqui no final")
    }

}
