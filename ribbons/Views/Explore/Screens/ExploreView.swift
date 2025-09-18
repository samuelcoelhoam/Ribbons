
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
    @State var shouldOpenInviteFriends = false
    @State var shouldOpenFriendList = false
    @State var shouldOpenChatList = false
    @State private var didLoadFeed = false
    
    @StateObject var notifications = PushNotificatioinViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack(alignment: .leading) {
                    
                    ScrollView(.horizontal) {
                        HStack() {
//                            Spacer()
                            
                            NavigationLink {
                                MediaSearchView()
                            } label: {
                                Text("Input Manual")
                            }
                            
                            
                            NavigationLink {
                                NotificationsView()
                            } label: {
                                CircleIcon(systemName: "bell.fill")
                            }
                            
                            NavigationLink {
                                FriendListView()
                            } label: {
                                Text("See Friends")
                            }

                            
                            if userRepository.currentUserModel != nil {
                                
                                NavigationLink {
                                    ProfileView(user: userRepository.currentUserModel, profileViewModel: ProfileViewModel())
                                } label: {
                                    if let pic = userRepository.currentUserModel?.profilePic {
                                        Image(uiImage: pic)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 36, height: 36)
                                            .clipShape(Circle())
                                            .overlay(
                                                Circle().stroke(.thickMaterial, lineWidth: 1)
                                            )
                                    } else {
                                        Image(systemName: "person.crop.circle.fill")
                                            .resizable()
                                            .scaledToFill()
                                            .font(.system(size: 20))
                                            .foregroundStyle(.secondaryText)
                                            .frame(width: 36, height: 36)
                                            .background(
                                                Circle()
                                                    .fill(.thickMaterial)
                                            )
                                    }
                                }
                                
                            }
                            
                        }
                        .padding()
                    }
                    
//                    Spacer()
                    
                    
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
                                                MatchCard(match: match)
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
                            exploreViewModel.allMedia.removeAll()
                            exploreViewModel.media.removeAll()
                            Task{
                                await backgroundService.syncWithAPIS()
                            }
                            await MainActor.run {
                                exploreViewModel.loadFeed()
                            }
                        }
                        .onAppear {
                            if !didLoadFeed {
                                Task {
                                    exploreViewModel.loadFeed()
                                }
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
        
            .navigationDestination(isPresented: $shouldOpenInviteFriends) {
                AddFriendsView()
            }
            .navigationDestination(isPresented: $shouldOpenFriendList) {
                FriendListView()
            }
            .navigationDestination(isPresented: $shouldOpenChatList) {
                ChatListView()
            }
            .navigationBarBackButtonHidden(true)
        }
    }
}


#Preview {
    ExploreView()
        .environmentObject(UserRepository.shared)
        .environmentObject(ExploreViewModel())
        .environmentObject(InterestService())
        .environmentObject(BackgroundSyncService())
}
