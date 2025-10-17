//
//  Flash.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 17/10/25.
//


import CloudKit
import Foundation

struct Flash {
    var id: CKRecord.ID
    var user: CKRecord.Reference
    var photo: CKRecord.Reference
    var date: Date
    
    init(record: CKRecord) {
        self.id = record.recordID
        self.user = record["user"] as! CKRecord.Reference
        self.photo = record["photo"] as! CKRecord.Reference
        self.date = record["date"] as? Date ?? Date()
    }
    
    init(id: CKRecord.ID, user: CKRecord.Reference, photo: CKRecord.Reference, date: Date) {
        self.id = id
        self.user = user
        self.photo = photo
        self.date = date
    }
    
    func toRecord() -> CKRecord {
        let record = CKRecord(recordType: "Flash", recordID: id)
        record["user"] = user
        record["photo"] = photo
        record["date"] = date
        return record
    }
    
    static func create(user: CKRecord.Reference, photo: CKRecord.Reference) -> Flash {
        return Flash(
            id: CKRecord.ID(recordName: UUID().uuidString),
            user: user,
            photo: photo,
            date: Date()
        )
    }
}
