//
//  MatchCacheManager.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/10/25.
//

import Foundation
import CloudKit
import SwiftData
import os

@MainActor
class MatchCacheManager {
    private let context: ModelContext
    private let log = Logger(subsystem: "ribbons", category: "MatchCache")

    init(context: ModelContext) {
        self.context = context
    }

    func saveMatches(_ matches: [Match]) {
        for match in matches {
            let entity = CachedMatch(
                id: match.id.uuidString,
                userIDs: match.users.map { $0.recordID.recordName },
                interestIDs: match.interests.map { $0.recordID.recordName },
                createdAt: match.createdAt
            )
            context.insert(entity)
        }

        do {
            try context.save()
            log.info("MatchCacheManager -> \(matches.count) matches salvos no cache")
        } catch {
            log.error("MatchCacheManager -> Erro ao salvar matches no cache: \(error.localizedDescription)")
        }
    }

    func getAllMatches() -> [CachedMatch] {
        let descriptor = FetchDescriptor<CachedMatch>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }

    func getMatches(forUserID userID: String) -> [CachedMatch] {
        let predicate = #Predicate<CachedMatch> { $0.userIDs.contains(userID) }
        let descriptor = FetchDescriptor<CachedMatch>(predicate: predicate, sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        return (try? context.fetch(descriptor)) ?? []
    }

    func deleteAllMatches() {
        do {
            try context.delete(model: CachedMatch.self)
            try context.save()
            log.info("MatchCacheManager -> Cache de matches limpo")
        } catch {
            log.error("MatchCacheManager -> Erro ao limpar cache: \(error.localizedDescription)")
        }
    }
}
