//
//  FriendCacheManager.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/10/25.
//

import Foundation
import SwiftData

@MainActor
final class FriendCacheManager {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func getCachedFriends(of ownerId: String, maxAge: TimeInterval = 3600) -> [User]? {
        let descriptor = FetchDescriptor<CachedFriend>(
            predicate: #Predicate { $0.ownerId == ownerId }
        )
        guard let cached = try? context.fetch(descriptor), !cached.isEmpty else {
            return nil
        }

        let isExpired = cached.contains { Date().timeIntervalSince($0.lastUpdated) > maxAge }
        return isExpired ? nil : cached.map { $0.toUser() }
    }

    func saveFriends(_ friends: [User], for ownerId: String) {
        let descriptor = FetchDescriptor<CachedFriend>(
            predicate: #Predicate { $0.ownerId == ownerId }
        )
        if let existing = try? context.fetch(descriptor) {
            for friend in existing { context.delete(friend) }
        }

        for user in friends {
            context.insert(CachedFriend(from: user, ownerId: ownerId))
        }

        try? context.save()
    }

    func clearCache(for ownerId: String? = nil) {
        if let ownerId {
            let descriptor = FetchDescriptor<CachedFriend>(
                predicate: #Predicate { $0.ownerId == ownerId }
            )
            if let existing = try? context.fetch(descriptor) {
                for friend in existing { context.delete(friend) }
            }
        } else {
            try? context.delete(model: CachedFriend.self)
        }

        try? context.save()
    }
}
