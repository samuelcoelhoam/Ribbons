//
//  MusicViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import Foundation
import MusicKit
import HardcoverAPI
import os
import SwiftUI
import CloudKit
import Combine 

@MainActor
class ExploreViewModel: ObservableObject {
    @ObservedObject var userRepository = UserRepository.shared
    @ObservedObject var matchMaker = SimilarityManager()
    @ObservedObject var matchService = MatchService()
    @Published var allMedia: [any MediaItem] = []
    @Published var media: [any MediaItem] = []
    @Published var matches: [Match] = []
    @Published var dataMatches: [Match] = []

    @Published var isLoading = false
    @Published var explosions: [EmojiExplosion] = []
    @Published var flashesFeed: [Flash] = []
    @Published var rains: [EmojiExplosion] = []
    
    private let logger = Logger(subsystem: "com.ribbons.app", category: "ExploreViewModel")
    @Published var userId: String
    
    init() {
        let userId = UserRepository.shared.returnUserID() ?? ""
        self.userId = userId
    }
    
    //MARK: Load Flashes
    
    func loadFlashesFeed() {
        // Certifica-se de que o usuário já foi carregado
        guard let currentUser = userRepository.currentUser else {
            logger.debug("loadFlashesFeed() -> currentUser ainda não carregado")
            userRepository.ensureUser { user in
                if user != nil {
                    self.loadFlashesFeed()
                }
            }
            return
        }
        
        isLoading = true
        
        // Monta lista de referências: usuário + amigos
        var allRefs: [CKRecord.Reference] = [
            CKRecord.Reference(recordID: currentUser.recordID, action: .none)
        ]
        
        let friendRefs = userRepository.friends.map {
            CKRecord.Reference(recordID: $0.recordID, action: .none)
        }
        
        allRefs.append(contentsOf: friendRefs)
        
        // Predicate para buscar Flashes do usuário e dos amigos
        let predicate = NSPredicate(format: "user IN %@", allRefs)
        let sort = NSSortDescriptor(key: "date", ascending: false)
        
        logger.debug("loadFlashesFeed() -> Buscando flashes de \(allRefs.count) pessoas (usuário + amigos)")
        
        CloudKitService.shared.fetch(
            recordType: "Flash",
            predicate: predicate
        ) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                switch result {
                case .success(let records):
                    let flashes = records.map { Flash(record: $0) }
                    self.logger.debug("loadFlashesFeed() -> Flashes carregados: \(flashes.count)")
                    self.flashesFeed = flashes
                    
                case .failure(let error):
                    self.logger.error("loadFlashesFeed() -> Erro ao carregar flashes: \(error.localizedDescription)")
                    self.flashesFeed = []
                }
            }
        }
    }
    //MARK: Load Feed
    
    func loadFeed() {
        guard !isLoading else { return }
        guard userRepository.currentUser != nil else {
            userRepository.ensureUser { result in
                if result != nil {
                    self.loadFeed()
                }
            }
            logger.debug("loadFeed() -> currentUser ainda não carregado")
            return
        }
        
        isLoading = true
        allMedia.removeAll()
        
        if let user = userRepository.currentUserModel {
            userRepository.fetchInterest(of: user) { myInterests in
                var tempMedia: [any MediaItem] = myInterests
                
                self.userRepository.fetchAllFriendsInterests { friendsInterests in
                    tempMedia.append(contentsOf: friendsInterests)
                    Task {
                        await self.findDatabaseMatches()
                    }
                    DispatchQueue.main.async {
                        self.allMedia = tempMedia.sorted(by: { $0.date > $1.date })
//                        self.matchService.findMatches(completion: { result in
//                            self.matches = result
//                        })

                        self.isLoading = false
                    }
                    
                }
            }
            
        }
        
        
        
    }
    
    func reload() {
        
        guard !isLoading else { return }
        guard userRepository.currentUser != nil else {
            userRepository.ensureUser { result in
                if result != nil {
                    self.loadFeed()
                }
            }
            logger.debug("loadFeed() -> currentUser ainda não carregado")
            return
        }
        
        isLoading = true
        allMedia.removeAll()
        
        if let user = userRepository.currentUserModel {
            userRepository.fetchInterest(of: user) { myInterests in
                var tempMedia: [any MediaItem] = myInterests
                
                self.userRepository.fetchAllFriendsInterests { friendsInterests in
                    tempMedia.append(contentsOf: friendsInterests)
                    Task {
                        await self.findDatabaseMatches()
                    }
                    DispatchQueue.main.async {
                        self.allMedia = tempMedia.sorted(by: { $0.date > $1.date })
                        self.matchService.findMatches(completion: { result in
                            self.matches += result
                            
                        })

                        self.isLoading = false
                    }
                    
                }
            }
            
        }
        
        
    }
    
    func findDatabaseMatches() async {
    
            await withCheckedContinuation { continuation in
                    matchService.fetchMatchesAsModel { result in
                        switch result {
                        case .success(let records):
                            self.matches = records
                        case .failure(let error):
                            print("Error fetching matches: \(error)")
                            self.matches = []
                        }
                        continuation.resume()
                    }
                }
    }
    
    
    
    // MARK: - Filter
    
    func filter(category: MediaCategory) {
        media.removeAll()
        media = allMedia.filter { $0.category == category }
    }
    
    func explode(emoji: String, from frame: CGRect) {
        let origin = CGPoint(x: frame.midX, y: frame.midY)
        let screen = UIScreen.main.bounds
        
        var newExplosions: [EmojiExplosion] = []
        
        for _ in 0..<15 {
            let explosion = EmojiExplosion(emoji: emoji, origin: origin)
            newExplosions.append(explosion)
        }
        
        // Adiciona todas de uma vez
        explosions.append(contentsOf: newExplosions)
        
        // Depois animamos cada uma separadamente
        for explosion in newExplosions {
            let randomX = CGFloat.random(in: -screen.width/2 ... screen.width/2)
            let randomY = CGFloat.random(in: -screen.height/2 ... screen.height/2)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
                withAnimation(.easeOut(duration: 1.2)) {
                    if let idx = self.explosions.firstIndex(where: { $0.id == explosion.id }) {
                        self.explosions[idx].offset = CGSize(width: randomX, height: randomY)
                        self.explosions[idx].opacity = 0
                    }
                }
            }
            
            // limpa depois da animação
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
                self.explosions.removeAll { $0.id == explosion.id }
            }
        }
    }
    
    func rain(emoji: String) {
        let screen = UIScreen.main.bounds

        for _ in 0...60 {
            let randomX = CGFloat.random(in: 0...screen.width)
            let startY = -50.0
            let delay = Double.random(in: 0...1.5)
            let endY = screen.height + 100
            let duration = Double.random(in: 1.8...3.2)

            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                var explosion = EmojiExplosion(
                    emoji: emoji,
                    origin: CGPoint(x: randomX, y: startY)
                )
                explosion.opacity = 0
                self.rains.append(explosion)

                withAnimation(.easeIn(duration: 0.25)) {
                    if let idx = self.rains.firstIndex(where: { $0.id == explosion.id }) {
                        self.rains[idx].opacity = 1.0
                    }
                }

                withAnimation(.easeIn(duration: duration)) {
                    if let idx = self.rains.firstIndex(where: { $0.id == explosion.id }) {
                        self.rains[idx].offset = CGSize(width: 0, height: endY)
                    }
                }

                DispatchQueue.main.asyncAfter(deadline: .now() + duration - 0.3) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        if let idx = self.rains.firstIndex(where: { $0.id == explosion.id }) {
                            self.rains[idx].opacity = 0
                        }
                    }
                }

                DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                    self.rains.removeAll { $0.id == explosion.id }
                }
            }
        }
    }




    
}
