//
//  User.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 20/08/25.
//

import CloudKit
import UIKit

struct User : Hashable, Identifiable {
    let recordID: CKRecord.ID
    var userId: String
    var email: String?
    var name: String?
    var profilePic: UIImage?
    var interests: [CKRecord.Reference]?

    var id: CKRecord.ID { recordID }
    
    init?(record: CKRecord) {
        guard let userId = record["userId"] as? String else { return nil }
        
        self.recordID = record.recordID
        self.userId = userId
        self.email = record["email"] as? String
        self.name = record["name"] as? String
        
        if let asset = record["profilePic"] as? CKAsset,
           let url = asset.fileURL,
           let data = try? Data(contentsOf: url),
           let image = UIImage(data: data) {
            self.profilePic = image
        }
        
        self.interests = record["interests"] as? [CKRecord.Reference]
    }
    
    init(
        userId: String,
        email: String? = nil,
        name: String? = nil,
        profilePic: UIImage? = nil,
        interests: [CKRecord.Reference]? = nil
    ) {
        self.recordID = CKRecord.ID(recordName: userId)
        self.userId = userId
        self.email = email
        self.name = name
        self.profilePic = profilePic
        self.interests = interests
    }
    
    func toCKRecord() -> CKRecord {
        let record = CKRecord(recordType: "User", recordID: recordID)
        record["userId"] = userId as CKRecordValue
        if let email = email { record["email"] = email as CKRecordValue }
        if let name = name { record["name"] = name as CKRecordValue }
        
        if let profilePic = profilePic,
           let data = profilePic.jpegData(compressionQuality: 0.8) {
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".jpg")
            try? data.write(to: tempURL)
            record["profilePic"] = CKAsset(fileURL: tempURL)
        }
        
        if let interests = interests {
            record["interests"] = interests as CKRecordValue
        }
        
        return record
    }
}
