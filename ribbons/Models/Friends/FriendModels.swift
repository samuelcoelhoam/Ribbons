//
//  FriendModels.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 29/08/25.
//

import Foundation
import Contacts
import CloudKit


enum FriendRequestStatus: String {
    case pending = "pending"
    case accepted = "accepted"
    case denied = "denied"
}

struct RegisteredContact {
    let contact: CNContact
    let userRecordID: CKRecord.ID
}

struct FriendRequest : Identifiable, Hashable {
    let id: CKRecord.ID
    let fromUser: CKRecord.Reference
    let toUser: CKRecord.Reference
    let date: Date
    let status: FriendRequestStatus
    let inviteToken: String
}

extension FriendRequest {
    init?(record: CKRecord) {
        guard
            let fromRef = record["fromUser"] as? CKRecord.Reference,
            let toRef = record["toUser"] as? CKRecord.Reference,
            let statusStr = record["status"] as? String,
            let token = record["inviteToken"] as? String,
            let status = FriendRequestStatus(rawValue: statusStr)
        else { return nil }

        self.id = record.recordID
        self.fromUser = fromRef
        self.toUser = toRef
        self.date = record.creationDate ?? Date()
        self.status = status
        self.inviteToken = token
    }
}
