//
//  Flash.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 17/10/25.
//


import CloudKit
import Foundation

struct Flash: Equatable {
    var id: CKRecord.ID
    var user: CKRecord.Reference
    var photo: CKRecord.Reference
    var date: Date
    var viewedBy: [CKRecord.Reference]
    
    init(record: CKRecord) {
        self.id = record.recordID
        self.user = record["user"] as! CKRecord.Reference
        self.photo = record["photo"] as! CKRecord.Reference
        self.date = record["date"] as? Date ?? Date()
        self.viewedBy = record["viewedBy"] as? [CKRecord.Reference] ?? []
    }
    
    init(id: CKRecord.ID, user: CKRecord.Reference, photo: CKRecord.Reference, date: Date, viewedBy: [CKRecord.Reference]) {
        self.id = id
        self.user = user
        self.photo = photo
        self.date = date
        self.viewedBy = viewedBy
    }
    
    var timeAgo: String {
            let formatter = RelativeDateTimeFormatter()
            formatter.unitsStyle = .short
            return formatter.localizedString(for: date, relativeTo: Date())
        }
        
    
    func toRecord() -> CKRecord {
        let record = CKRecord(recordType: "Flash", recordID: id)
        record["user"] = user
        record["photo"] = photo
        record["date"] = date
        record["viewedBy"] = viewedBy
        return record
    }
    
    static func create(user: CKRecord.Reference, photo: CKRecord.Reference) -> Flash {
        return Flash(
            id: CKRecord.ID(recordName: UUID().uuidString),
            user: user,
            photo: photo,
            date: Date(),
            viewedBy: []
        )
    }
}

struct UserFlashes: Equatable {
    let user: CKRecord.Reference
    var flashes: [Flash]

    static func ==(lhs: UserFlashes, rhs: UserFlashes) -> Bool {
        lhs.user.recordID == rhs.user.recordID
    }
}

extension Flash {
    static func == (lhs: Flash, rhs: Flash) -> Bool {
        return lhs.id == rhs.id
    }
}
