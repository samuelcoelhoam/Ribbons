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
    @Published var allMedia: [MediaItem] = []
    @Published var media: [MediaItem] = []
    @Published var matches: [MatchModel] = []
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
        isLoading = true
        self.allMedia = []

        userRepository.fetchMyInterests { myInterests in
            self.allMedia += myInterests
            
            self.userRepository.fetchAllFriendsInterests { friendsInterests in
                self.allMedia += friendsInterests
                self.matches = self.matchMaker.findMatches(myRecords: myInterests,
                                                           friendRecords: friendsInterests)
                self.allMedia.shuffle()
                self.isLoading = false
            }
        }
    }



    
    // MARK: - Filter
    
    func filter(category: MediaCategory) {
        media.removeAll()
        media = allMedia.filter { $0.category == category }
    }
}
