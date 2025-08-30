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

struct FriendRequest {
    let id: CKRecord.ID
    let fromUser: CKRecord.ID
    let toUser: CKRecord.ID
    let date: Date
    let status: FriendRequestStatus
    let inviteToken: String
}
