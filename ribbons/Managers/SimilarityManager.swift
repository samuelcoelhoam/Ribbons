//
//  SimilarityManager.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 02/09/25.
//

import Foundation
import NaturalLanguage
import Vision
import UIKit
import os

struct MatchModel: Identifiable {
    var id: UUID
    let media: MediaItem
    let me: User
    let friend: User
}


struct MediaEmbedding {
    let record: MediaItem
    let vector: [Double]
}

struct MediaResult {
    let record: MediaItem
    let similarityPercente: Double
}

class EmbeddingGenerator {
    
    private let textEmbedding: NLEmbedding?
    private var log = Logger()
    
    init() {
        self.textEmbedding = NLEmbedding.sentenceEmbedding(for: .portuguese)
    }
    
    func textVector(for record: MediaItem) -> [Double] {
        if let displayName = record.displayName, let details = record.details {
            let text = ([displayName] + details).joined(separator: " ")
            guard let embedding = textEmbedding,
                  let vector = embedding.vector(for: text) else {
                log.error("info: textVector() -> Warning: Could not generate text embedding for '\(text) ")
                return []
            }
            return vector.map { Double($0) }
        } else {
            return []
        }
    }
    
    func categoryVector(for category: MediaCategory) -> [Double] {
        let allCategories = MediaCategory.allCases
        return allCategories.map { $0 == category ? 1.0 : 0.0 }
    }
    
    func embedding(for record: MediaItem) -> MediaEmbedding {
        let textVec = textVector(for: record)
        let catVec = categoryVector(for: record.category)
        let combined = textVec + catVec
        return MediaEmbedding(record: record, vector: combined)
    }
}

class SimilarityManager: ObservableObject {

    @Published var matches: [MatchModel] = []

    init() {}

    static func cosineSimilarity(_ a: [Double], _ b: [Double]) -> Double {
        guard !a.isEmpty, !b.isEmpty, a.count == b.count else { return 0.0 }
        
        let dot = zip(a, b).map(*).reduce(0, +)
        let normA = sqrt(a.map { $0 * $0 }.reduce(0, +))
        let normB = sqrt(b.map { $0 * $0 }.reduce(0, +))
        
        guard normA > 0 && normB > 0 else { return 0.0 }
        return dot / (normA * normB)
    }

    func findMatches(myRecords: [MediaItem],
                            friendRecords: [MediaItem],
                            topK: Int = 1,
                     minSimilarity: Double = 0.9999999 ) -> [MatchModel] {
        
        let generator = EmbeddingGenerator()
        let userEmbeddings = myRecords.map { generator.embedding(for: $0) }
        let friendEmbeddings = friendRecords.map { generator.embedding(for: $0) }
        
        var matches: [MatchModel] = []
        
        for userItem in userEmbeddings {
            guard !userItem.vector.isEmpty else { continue }
            
            let scoredFriends = friendEmbeddings.compactMap { friendItem -> MediaResult? in
                guard !friendItem.vector.isEmpty else { return nil }
                let similarity = SimilarityManager.cosineSimilarity(userItem.vector, friendItem.vector)
                return similarity >= minSimilarity ? MediaResult(record: friendItem.record, similarityPercente: similarity * 100) : nil
            }
            .sorted { $0.similarityPercente > $1.similarityPercente }
            .prefix(topK)
            
            for result in scoredFriends {
                if let meUser = userItem.record.owner, let friendUser = result.record.owner {
                    let match = MatchModel(id: UUID(), media: userItem.record, me: meUser, friend: friendUser)
                    matches.append(match)
                }
            }
        }
        
        return matches
    }
}
