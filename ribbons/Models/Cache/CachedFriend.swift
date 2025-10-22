//
//  CachedFriend.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/10/25.
//

import Foundation
import SwiftData
import UIKit

@Model
final class CachedFriend {
    @Attribute(.unique) var id: String
    var name: String?
    var email: String?
    var profilePicData: Data?
    var ownerId: String
    var lastUpdated: Date

    init(from user: User, ownerId: String) {
        self.id = user.userId
        self.name = user.name
        self.email = user.email
        self.profilePicData = user.profilePic?.jpegData(compressionQuality: 0.8)
        self.ownerId = ownerId
        self.lastUpdated = Date()
    }

    func toUser() -> User {
        var image: UIImage? = nil
        if let data = profilePicData {
            image = UIImage(data: data)
        }
        return User(
            userId: id,
            email: email,
            name: name,
            profilePic: image,
            interests: nil
        )
    }
}
