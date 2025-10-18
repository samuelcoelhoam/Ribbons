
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
    let chatService = ChatService.shared
    @EnvironmentObject var backgroundService: BackgroundSyncService
    @EnvironmentObject private var chatListViewModel: ChatListViewModel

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
                    ExploreHeaderView()
                        .accessibilityLabel("Explore Header")

                    if exploreViewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 16) {
                                FlashSectionView()
                                MatchesSectionView()
                                InterestFilterView(shouldOpenManualInput: $shouldOpenManualInput, selectedCategory: $selectedCategory, filters: filters)
                                FeedSection(selectedCategory: $selectedCategory, services: services)
                            }
                            
                        }
                        .scrollIndicators(.never)
                        .ignoresSafeArea(.keyboard, edges: .bottom)
                        .padding(.bottom)
                        .refreshable {
                            Task {
                                await chatService.loadChats()
                                
                                exploreViewModel.allMedia.removeAll()
                                exploreViewModel.media.removeAll()
                            }
                            
                            Task { await backgroundService.syncWithAPIS() }
                            await MainActor.run {
                                exploreViewModel.loadFeed()
                                exploreViewModel.loadFlashesFeed()
                            }
                        }
                    }
                }
                ForEach(exploreViewModel.explosions) { explosion in
                        Text(explosion.emoji)
                            .font(.largeTitle)
                            .position(explosion.origin)
                            .offset(explosion.offset)
                            .opacity(explosion.opacity)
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
