//
//  MatchModels.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 11/09/25.
//

import Foundation
import CloudKit
import os

struct Match: Identifiable, Equatable {
    static func == (lhs: Match, rhs: Match) -> Bool {
        lhs.id == rhs.id
    }
    
    var id: UUID
    let users: [User]
    let interests: [InterestItem]
    let createdAt: Date
    
    var logger = Logger()

    init(users: [User], interests: [InterestItem], createdAt: Date = Date.now) {
        self.id = UUID()
        self.users = users
        self.interests = interests
        self.createdAt = createdAt
    }
    
    init(id: String, users: [User], interests: [InterestItem], createdAt: Date = Date.now) {
        self.id = UUID(uuidString: id) ?? UUID()
        self.users = users
        self.interests = interests
        self.createdAt = createdAt
    }

    func toCKRecord() -> CKRecord {
        let record = CKRecord(recordType: "Match")

        let userRefs = users.map { CKRecord.Reference(recordID: $0.recordID, action: .none) }
        record["users"] = userRefs as CKRecordValue

        let interestRefs = interests.compactMap { interest -> CKRecord.Reference? in
            let rid = interest.recordID
            let ownerName = interest.owner?.name
            logger.debug("toCKRecord() -> Associando interesse ao Match. Interest ID: \(rid.recordName), Nome do dono: \(ownerName ?? "ERROR")")
            return CKRecord.Reference(recordID: rid, action: .none)
        }
        record["interests"] = interestRefs as CKRecordValue
        record["createdAt"] = Date.now
        record["id"] = id.uuidString as CKRecordValue

        logger.debug("toCKRecord() -> Total de interesses associados: \(interestRefs.count)")

        return record
    }
}

struct MediaEmbedding {
    let record: InterestItem
    let vector: [Double]
}

struct MediaResult {
    let myRecord: MediaItem
    let friendRecord: MediaItem
    let similarityPercente: Double
}
