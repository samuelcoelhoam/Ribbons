
//
//  ExploreView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import SwiftUI

struct ExploreView: View {
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @EnvironmentObject var interestService: InterestService
    @EnvironmentObject var backgroundService: BackgroundSyncService

    @State private var selectedCategory: MediaCategory? = nil
    @State private var shouldOpenInviteFriends = false
    @State private var shouldOpenFriendList = false
    @State private var shouldOpenChatList = false
    @State private var shouldOpenManualInput = false
    @State private var didLoadFeed = false

    var filters: [MediaCategory] = [.album, .artist, .channel, .game, .book]
    var services: [Service] = [.appleMusic, .hardcover, .youtube, .steam]

    var body: some View {
        NavigationStack {
            ZStack {
                VStack(alignment: .leading) {
                    ExploreHeaderView(shouldOpenManualInput: $shouldOpenManualInput)
                    Spacer()

                    if exploreViewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 16) {
                                MatchesSectionView()
                                InterestFilterView(selectedCategory: $selectedCategory, filters: filters)
                                FeedSection(selectedCategory: $selectedCategory, services: services)
                            }
                        }
                        .padding(.vertical)
                        .refreshable {
                            exploreViewModel.allMedia.removeAll()
                            exploreViewModel.media.removeAll()
                            Task { await backgroundService.syncWithAPIS() }
                            await MainActor.run { exploreViewModel.loadFeed() }
                        }
                        .onAppear {
                            if !didLoadFeed {
                                Task { exploreViewModel.loadFeed() }
                                didLoadFeed = true
                            }
                        }
                    }
                }
            }
            .background(
                Image(.backgroundStandard)
                    .resizable()
                    .ignoresSafeArea()
                    .scaledToFill()
            )
            .navigationDestination(isPresented: $shouldOpenInviteFriends) { AddFriendsView() }
            .navigationDestination(isPresented: $shouldOpenFriendList) { FriendListView() }
            .navigationDestination(isPresented: $shouldOpenChatList) { ChatListView() }
            .sheet(isPresented: $shouldOpenManualInput) {
                MediaSearchView()
                    .presentationBackground(.thinMaterial)
                    .presentationDetents([.large, .medium])
                    .presentationDragIndicator(.visible)
            }
            .navigationBarBackButtonHidden(true)
        }
    }
}
