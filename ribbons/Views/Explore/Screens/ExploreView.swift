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
    @EnvironmentObject var chatService: ChatService
    @EnvironmentObject var backgroundService: BackgroundSyncService
    @State private var selectedCategory: MediaCategory? = nil
    @State var shouldOpenInviteFriends = false
    @State var shouldOpenFriendList = false
    @State private var didLoadFeed = false
    
    @StateObject var notifications = PushNotificatioinViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack(alignment: .leading) {
//                    ScrollView(.horizontal) {
//                                           HStack {
//                                               Button {
//                                                   shouldOpenInviteFriends = true
//                                               } label: {
//                                                   Text("Add Friends")
//                                                       .foregroundStyle(.pink)
//                                               }
//                                               .buttonStyle(.bordered)
//                                               
//                                               
//                                               Button {
//                                                   shouldOpenFriendList = true
//                                               } label: {
//                                                   Text("See Friends")
//                                                       .foregroundStyle(.pink)
//                                               }
//                                               .buttonStyle(.bordered)
//                                               
//                                               NavigationLink {
//                                                   ChatListView()
//                                                       .environmentObject(chatService)
//                                                       .environmentObject(exploreViewModel)
//                                               } label: {
//                                                   Text("View Chats")
//                                                       .foregroundStyle(.pink)
//                                               }
//                                               .buttonStyle(.bordered)
//                                               
//                                               Button {
//                                                   Task {
//                                                       await backgroundService.syncWithAPIS()
//                                                   }
//                                               } label: {
//                                                   Text("Update")
//                                                       .foregroundStyle(.pink)
//                                               }
//                                               .buttonStyle(.bordered)
//                                               
//                                               Button {
//                                                   MatchService.shared.findMatchesAndNotify()
//                                               } label: {
//                                                   Text("Save Matches")
//                                                       .foregroundStyle(.pink)
//                                               }
//                                               .buttonStyle(.bordered)
//                                               
//                                               NavigationLink {
//                                                   FriendRequestView()
//                                               } label: {
//                                                   Text("See Friend Request")
//                                                       .foregroundStyle(.pink)
//                                               }
//                                               .buttonStyle(.bordered)
//                                               
//                                               Button {
//                                                   notifications.requestNotificationPermission()
//                                               } label: {
//                                                   Text("Notifications - Permission")
//                                                       .foregroundStyle(.pink)
//                                               }
//                                               .buttonStyle(.bordered)
//                                               
//                                               Button {
//                                                   notifications.subscribeToNotifications()
//                                               } label: {
//                                                   Text("Notifications - Subscription")
//                                                       .foregroundStyle(.pink)
//                                               }
//                                               .buttonStyle(.bordered)
//                                               
//                                               NavigationLink {
//                                                   ConfigurationView()
//                                               } label: {
//                                                   Text("Open Configuration")
//                                                       .foregroundStyle(.pink)
//                                               }
//                                               .buttonStyle(.bordered)
//                                           }
//                                       }
                    if exploreViewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        
                        ScrollView {
                            VStack(alignment: .leading, spacing: 16) {
                                
                                
                                Text("Matches")
                                    .font(.archivo(24, weight: .bold))
                                    .foregroundStyle(.terciaryText.opacity(0.4))
                                    .padding(.horizontal)
                                
                                if !exploreViewModel.matches.isEmpty {
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        LazyHStack(spacing: 20) {
                                            ForEach(exploreViewModel.matches, id: \.id) { match in
                                                MatchCard(match: match, userRepository: userRepository)
                                                    .environmentObject(chatService)
                                                    .environmentObject(exploreViewModel)
                                            }
                                        }
                                        .padding(.horizontal)
                                    }
                                } else {
                                    Text("When someone has an affinity with you, matches will appear here")
                                        .font(.archivo(14, weight: .regular))
                                        .foregroundStyle(.terciaryText)
                                        .multilineTextAlignment(.center)
                                        .padding(.horizontal, 50)
                                        .padding(.vertical)
                                }
                                
                                
                                Text("Interest")
                                    .font(.archivo(24, weight: .bold))
                                    .foregroundStyle(.terciaryText.opacity(0.4))
                                    .padding(.horizontal)
                                    .padding(.top)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 20) {
                                        
                                        Button { selectedCategory = nil } label: {
                                            Text("All")
                                                .font(.archivo(16, weight: .regular))
                                                .foregroundStyle(selectedCategory == nil ? Color.white : Color.gray.opacity(0.9))
                                                .padding(.horizontal, 15)
                                                .padding(.vertical, 8)
                                                .background(
                                                    Capsule()
                                                        .fill(selectedCategory == nil ? Color.primaryText : Color.gray.opacity(0.1))
                                                )
                                        }
                                        
                                        ForEach(MediaCategory.allCases) { media in
                                            Button {
                                                selectedCategory = media
                                                exploreViewModel.filter(category: media)
                                            } label: {
                                                Text(media.label)
                                                    .font(.archivo(16, weight: .regular))
                                                    .foregroundStyle(selectedCategory == media ? Color.white : Color.gray.opacity(0.9))
                                                    .padding(.horizontal, 8)
                                                    .padding(.vertical, 8)
                                                    .background(
                                                        Capsule()
                                                            .fill(selectedCategory == media ? Color.primaryText : Color.gray.opacity(0.1))
                                                    )
                                            }
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                                
                                ScrollView {
                                    if let category = selectedCategory {
                                        FilterView(category: category)
                                    } else {
                                        FeedView()
                                    }
                                }
                            }
                            
                        }
                        .padding(.vertical)
                        .refreshable {
                            chatService.loadChats()
                            exploreViewModel.allMedia.removeAll()
                            exploreViewModel.media.removeAll()
                            await MainActor.run {
                                exploreViewModel.loadFeed()
                            }
                        }
                    }
                }
            }
            .background(
                Image(.backgroundStandard)
                    .ignoresSafeArea()
                    .scaledToFill()
                
            )
        }
        .navigationDestination(isPresented: $shouldOpenInviteFriends) {
            AddFriendsView()
        }
        .navigationDestination(isPresented: $shouldOpenFriendList) {
            FriendListView()
        }
        .navigationBarBackButtonHidden(true)
    }
}
