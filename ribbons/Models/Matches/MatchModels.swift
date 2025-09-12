//
//  MatchModels.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 11/09/25.
//

import Foundation
import CloudKit
import os

struct MatchModel: Identifiable {
    var id: UUID
    let media: MediaItem
    let userA: User
    let userB: User
    
    func toCKRecord() -> CKRecord{
        let record = CKRecord(recordType: "Match")
        let interest = media.toInterest(owner: userA.recordID)
        let mediaMatch = interest.toCKRecord()
        record["userA"] = CKRecord.Reference(recordID: userA.recordID, action: .deleteSelf) as CKRecord.Reference
        record["userB"] = CKRecord.Reference(recordID: userB.recordID, action: .deleteSelf) as CKRecord.Reference
        record["media"] = CKRecord.Reference(recordID: mediaMatch.recordID, action: .deleteSelf) as CKRecord.Reference
        return record
    }
}

struct Match: Identifiable {
    var id: UUID
    let users: [User]
    let interests: [InterestItem]
    
    var logger = Logger()
    
    init(users: [User], interests: [InterestItem]) {
        self.id = UUID()
        self.users = users
        self.interests = interests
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
