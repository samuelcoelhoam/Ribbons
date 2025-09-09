//
//  UserInterest.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 09/09/25.
//

import Foundation
import CloudKit

struct UserInterest {
    var date: Date
    var interest: Interest
    var user: User
    var playCount: Int
    
    func toCKRecord() -> CKRecord {
        let recordID = CKRecord.ID(recordName: UUID().uuidString)
        let record = CKRecord(recordType: "UserInterest", recordID: recordID)
        

        record["user"] = CKRecord.Reference(recordID: user.recordID, action: .deleteSelf)
        record["interest"] = CKRecord.Reference(recordID: interest.recordID, action: .deleteSelf)
        

        record["date"] = date as CKRecordValue
        record["playCount"] = playCount as CKRecordValue
        
        return record
    }
}
