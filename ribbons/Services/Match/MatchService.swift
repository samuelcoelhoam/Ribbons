//
//  MatchService.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 02/09/25.
//

import Foundation
import CloudKit
import os

class MatchService {
    let userRepository = UserRepository.shared
    @Published var matches: [Match] = []
    var matchMaker = SimilarityManager()
    let logger = Logger()
    
    static let shared = MatchService()
    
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
        
        let userRef = CKRecord.Reference(recordID: user.recordID, action: .deleteSelf)
        let friendRef = CKRecord.Reference(recordID: friend.recordID, action: .deleteSelf)
        
        let interestRefs = match.interests.map { interest in
            CKRecord.Reference(recordID: interest.recordID, action: .deleteSelf)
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
    
    func findMatches() {
        userRepository.fetchMyInterests { myInterests in
            self.userRepository.fetchAllFriendsInterests { friendsInterests in
                self.matches = self.matchMaker.findMatches(myRecords: myInterests,
                                                           friendRecords: friendsInterests)
                
                self.saveNewMatches(matches: self.matches) { savedRefs in
                    self.logger.info("findMatches() -> \(savedRefs.count) matches novos salvos no banco.")
                }
            }
        }
    }

}

