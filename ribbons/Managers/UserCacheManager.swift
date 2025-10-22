//
//  UserCacheManager.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/10/25.
//

import Foundation
import SwiftData

@MainActor
final class UserCacheManager {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func getCachedUser(by userId: String, maxAge: TimeInterval = 3600) -> User? {
        let descriptor = FetchDescriptor<CachedUser>(
            predicate: #Predicate { $0.userId == userId }
        )
        guard let cached = try? context.fetch(descriptor).first else {
            return nil
        }

        let isExpired = Date().timeIntervalSince(cached.lastUpdated) > maxAge
        return isExpired ? nil : cached.toUser()
    }

    func saveUser(_ user: User) {
        if let existing = getCachedEntity(user.userId) {
            context.delete(existing)
        }
        let cached = CachedUser(from: user)
        context.insert(cached)
        try? context.save()
    }

    private func getCachedEntity(_ userId: String) -> CachedUser? {
        let descriptor = FetchDescriptor<CachedUser>(
            predicate: #Predicate { $0.userId == userId }
        )
        return try? context.fetch(descriptor).first
    }

    func clearCache() {
        try? context.delete(model: CachedUser.self)
        try? context.save()
    }
}
