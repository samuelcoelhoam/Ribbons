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
import CloudKit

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
    
    func embedding(for record: InterestItem) -> MediaEmbedding {
        let textVec = textVector(for: record)
        let catVec = categoryVector(for: record.category)
        let combined = textVec + catVec
        return MediaEmbedding(record: record, vector: combined)
    }
}

class SimilarityManager: ObservableObject {
    let userRepository = UserRepository.shared
    private var log = Logger(subsystem: "ribbons", category: "SimilarityManager")

    @Published var matches: [Match] = []

    init() {}

    static func cosineSimilarity(_ a: [Double], _ b: [Double]) -> Double {
        guard !a.isEmpty, !b.isEmpty, a.count == b.count else { return 0.0 }
        
        let dot = zip(a, b).map(*).reduce(0, +)
        let normA = sqrt(a.map { $0 * $0 }.reduce(0, +))
        let normB = sqrt(b.map { $0 * $0 }.reduce(0, +))
        
        guard normA > 0 && normB > 0 else { return 0.0 }
        return dot / (normA * normB)
    }

    @MainActor func findMatches(myRecords: [InterestItem],
                     friendRecords: [InterestItem],
                     topK: Int = 1,
                     minSimilarity: Double = 0.99999999999999) -> [Match] {

        log.info("findMatches() -> Iniciando busca de matches. myRecords: \(myRecords.count), friendRecords: \(friendRecords.count), topK: \(topK), minSim: \(minSimilarity).")

        let generator = EmbeddingGenerator()
        let userEmbeddings = myRecords.map { generator.embedding(for: $0) }.filter { !$0.vector.isEmpty }
        let friendEmbeddings = friendRecords.map { generator.embedding(for: $0) }.filter { !$0.vector.isEmpty }

        log.info("findMatches() -> Gerados \(userEmbeddings.count) embeddings do usuário e \(friendEmbeddings.count) embeddings do amigo.")

        var results: [Match] = []

        guard userRepository.currentUser != nil else {
            userRepository.ensureUser { result in
                print()
            }
            log.error("findMatches() -> currentUser não encontrado no repositório.")
            return []
        }

        for userItem in userEmbeddings {
            log.debug("findMatches() -> Comparando interesse do usuário '\(userItem.record.displayName ?? "sem nome")'.")
            
            let scored = friendEmbeddings.compactMap { friendItem -> (MediaEmbedding, Double)? in
                guard friendItem.vector.count == userItem.vector.count else {
                    log.error("findMatches() -> Dimensão incompatível entre vetores: \(userItem.vector.count) vs \(friendItem.vector.count).")
                    return nil
                }
                let sim = SimilarityManager.cosineSimilarity(userItem.vector, friendItem.vector)
                log.debug("findMatches() -> Similaridade entre '\(userItem.record.displayName ?? "-")' e '\(friendItem.record.displayName ?? "-")': \(sim)")
                return sim >= minSimilarity ? (friendItem, sim) : nil
            }
            .sorted { $0.1 > $1.1 }
            .prefix(topK)
            
            if let currentUserModel = userRepository.currentUserModel {
                for (friendItem, sim) in scored {
                    guard let friendUser = friendItem.record.owner else {
                        log.error("findMatches() -> friendItem não possui owner.")
                        continue
                    }

                    let myInterest = userItem.record
                    let friendInterest = friendItem.record
                    
                    let match = Match(
                        users: [currentUserModel, friendUser],
                        interests: [myInterest, friendInterest]
                    )
                    
                    log.info("findMatches() -> Match criado! User: \(currentUserModel.name ?? "ERROR"), Friend: \(friendUser.name ?? "ERROR"), Interests: [\(myInterest.displayName ?? "ERROR"), \(friendInterest.displayName ?? "ERROR")], Similaridade: \(sim).")
                    
                    results.append(match)
                }
            }
        }
        
        log.info("findMatches() -> Total de matches encontrados: \(results.count).")
        return results
    }
}
