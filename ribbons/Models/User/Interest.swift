//
//  Interest.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 20/08/25.
//
import CloudKit
 
struct Interest: Identifiable {
    let recordID: CKRecord.ID
    let user: CKRecord.Reference
    let id: String
    let displayName: String
    let details: [String]
    let imageURL: String?
    let service: Service
    let category: MediaCategory
    let playCount: Int
    let date: Date
    
    init?(record: CKRecord) {
        guard let id = record["id"] as? String,
              let user = record["user"] as? CKRecord.Reference,
              let categoryString = record["category"] as? String,
              let category = MediaCategory(rawValue: categoryString), 
              let displayName = record["displayName"] as? String,
              let date = record["date"] as? Date else { return nil }
        
        self.recordID = record.recordID
        self.user = user
        self.id = id
        self.category = category
        self.displayName = displayName
        self.details = record["details"] as? [String] ?? []
        self.service = Service(rawValue: record["service"] as? String ?? "") ?? .unknown
        self.imageURL = record["imageURL"] as? String
        self.date = date
        self.playCount = 1
    }
    
    init(
        id: String,
        user: CKRecord.Reference,
        displayName: String,
        details: [String],
        imageURL: String?,
        service: Service,
        category: MediaCategory,
        date: Date
    ) {
        self.recordID = CKRecord.ID(recordName: UUID().uuidString) 
        self.id = id
        self.user = user
        self.displayName = displayName
        self.details = details
        self.imageURL = imageURL
        self.service = service
        self.category = category
        self.date = date
        self.playCount = 1
    }
    
    func toCKRecord() -> CKRecord {
        let record = CKRecord(recordType: "Interest", recordID: recordID)
        record["id"] = id as CKRecordValue
        record["category"] = category.rawValue as CKRecordValue
        record["user"] = user as CKRecord.Reference
        record["displayName"] = displayName as CKRecordValue
        record["details"] = details as CKRecordValue
        record["service"] = service.rawValue as CKRecordValue
        record["playCount"] = playCount as CKRecordValue
        if let imageURL = imageURL {record["imageURL"] = imageURL as CKRecordValue; print("tinha url: \(imageURL)")} else {print("\(displayName) não tem url")}
        record["date"] = date as CKRecordValue
        return record
    }
}
