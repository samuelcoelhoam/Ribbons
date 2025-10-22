//
//  CachedUser.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/10/25.
//

import Foundation
import SwiftData
import UIKit

@Model
final class CachedUser {
    @Attribute(.unique) var userId: String
    var email: String?
    var name: String?
    var profilePicData: Data?
    var lastUpdated: Date

    init(from user: User) {
        self.userId = user.userId
        self.email = user.email
        self.name = user.name
        self.profilePicData = user.profilePic?.jpegData(compressionQuality: 0.8)
        self.lastUpdated = Date()
    }

    func toUser() -> User {
        var image: UIImage? = nil
        if let data = profilePicData {
            image = UIImage(data: data)
        }
        return User(
            userId: userId,
            email: email,
            name: name,
            profilePic: image,
            interests: nil
        )
    }
}
