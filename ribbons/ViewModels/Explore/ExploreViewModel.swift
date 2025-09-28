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
    @Published var isLoading = false
    
    private let logger = Logger(subsystem: "com.ribbons.app", category: "ExploreViewModel")
    @Published var userId: String

    init() {
        let userId = UserRepository.shared.returnUserID() ?? ""
        self.userId = userId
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
                    
                    DispatchQueue.main.async {
                        self.allMedia = tempMedia.sorted(by: { $0.date < $1.date })
                        self.matchService.findMatches(completion: { result in
                            self.matches = result
                        })
                        self.isLoading = false
                    }
                }
            }
        }
    }




    
    // MARK: - Filter
    
    func filter(category: MediaCategory) {
        media.removeAll()
        media = allMedia.filter { $0.category == category }
    }
}
