//
//  InterestCacheManager.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/10/25.
//

import Foundation
import SwiftData
import CloudKit

@MainActor
class InterestCacheManager {
    private let context: ModelContext
    
    init(context: ModelContext) {
        self.context = context
    }
    
    func saveInterests(_ newInterests: [InterestItem], for userID: String) {
        let descriptor = FetchDescriptor<CachedInterest>(
            predicate: #Predicate { $0.userID == userID }
        )
        
        guard let existing = try? context.fetch(descriptor) else { return }
        let existingMap = Dictionary(uniqueKeysWithValues: existing.map { ($0.recordID, $0) })
        
        var updatedOrNew = 0
        var deleted = 0
        for interest in newInterests {
            let recordName = interest.recordID.recordName
            
            if let cached = existingMap[recordName] {
                if cached.comment != interest.comment ||
                    cached.rate != interest.rate ||
                    cached.displayName != interest.displayName ||
                    cached.imageURL != interest.imageURL {
                    
                    cached.comment = interest.comment
                    cached.rate = interest.rate
                    cached.displayName = interest.displayName
                    cached.imageURL = interest.imageURL
                    cached.category = interest.category.rawValue
                    cached.date = interest.date
                    updatedOrNew += 1
                }
            } else {
                let newCache = CachedInterest(from: interest, userID: userID)
                context.insert(newCache)
                updatedOrNew += 1
            }
        }
        
        let incomingIDs = Set(newInterests.map { $0.recordID.recordName })
        for existingInterest in existing where !incomingIDs.contains(existingInterest.recordID) {
            context.delete(existingInterest)
            deleted += 1
        }
        
        try? context.save()
        
        print("Cache atualizado: \(updatedOrNew) novos/alterados, \(deleted) removidos para usuário \(userID)")
    }

    
    func getCachedInterests(for userID: String) -> [InterestItem]? {
        let descriptor = FetchDescriptor<CachedInterest>(
            predicate: #Predicate { $0.userID == userID }
        )
        
        guard let results = try? context.fetch(descriptor), !results.isEmpty else {
            return nil
        }
        
        return results.map { $0.toInterest(user: nil) }
    }
    
    func deleteInterests(for userID: String) {
        let descriptor = FetchDescriptor<CachedInterest>(
            predicate: #Predicate { $0.userID == userID }
        )
        
        if let old = try? context.fetch(descriptor) {
            for interest in old {
                context.delete(interest)
            }
            try? context.save()
        }
    }
    
    func clearAll() {
        let descriptor = FetchDescriptor<CachedInterest>()
        if let all = try? context.fetch(descriptor) {
            for i in all {
                context.delete(i)
            }
            try? context.save()
        }
    }
}
