//
//  CachedInterest.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/10/25.
//

import Foundation
import SwiftData
import CloudKit
import UIKit

@Model
final class CachedInterest {
    @Attribute(.unique) var recordID: String
    var userID: String
    var displayName: String?
    var imageURL: String?
    var category: String
    var date: Date
    var comment: String?
    var rate: Int?
    
    init(from interest: InterestItem, userID: String) {
        self.recordID = interest.recordID.recordName
        self.userID = userID
        self.displayName = interest.displayName
        self.imageURL = interest.imageURL
        self.category = interest.category.rawValue
        self.date = interest.date
        self.comment = interest.comment
        self.rate = interest.rate
    }
    
    func toInterest(user: User?) -> InterestItem {
        InterestItem(
            owner: user,
            recordID: CKRecord.ID(recordName: recordID),
            id: recordID,
            displayName: displayName,
            imageURL: imageURL,
            category: MediaCategory(rawValue: category) ?? .album,
            date: date,
            comment: comment,
            rate: rate
        )
    }
}

