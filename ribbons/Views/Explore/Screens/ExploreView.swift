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
    @State private var selectedCategory: MediaCategory? = nil
    @State var shouldOpenInviteFriends = false
    @State var shouldOpenFriendList = false
    @State private var didLoadFeed = false
    
    var body: some View {
        NavigationStack {
            VStack {
                
                HStack {
                    Button {
                        shouldOpenInviteFriends = true
                    } label: {
                        Text("Add Friends")
                            .foregroundStyle(.pink)
                    }
                    .buttonStyle(.bordered)
                    
                    
                    Button {
                        shouldOpenFriendList = true
                    } label: {
                        Text("See Friends")
                            .foregroundStyle(.pink)
                    }
                    .buttonStyle(.bordered)
                    
                }
                
                
                .padding()
                
                Spacer()
                
                ScrollView(.horizontal) {
                    HStack(spacing: 20) {
                        ForEach(MediaCategory.allCases) { media in
                            Button {
                                if selectedCategory == media {
                                    selectedCategory = nil
                                    exploreViewModel.media.removeAll()
                                } else {
                                    selectedCategory = media
                                    exploreViewModel.filter(category: media)
                                }
                            } label: {
                                Text(media.label)
                                    .foregroundStyle(selectedCategory == media ? Color.white : Color.gray.opacity(0.9))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(selectedCategory == media ? Color.pink : Color.gray.opacity(0.2))
                                    )
                                    .foregroundColor(selectedCategory == media ? .white : .primary)
                            }
                        }
                    }
                }
                
                if exploreViewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    
                    ScrollView {
                        VStack {
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 20) {
                                    ForEach(exploreViewModel.matches, id: \.id) { match in
                                        MatchCard(match: match)
                                    }
                                }
                            }
                            
                            .padding()
                            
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
                        Task {
                            exploreViewModel.media.removeAll()
                            
                            if let category = selectedCategory {
                                exploreViewModel.filter(category: category)
                            } else {
                                exploreViewModel.loadFeed()
                            }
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
        .navigationDestination(isPresented: $shouldOpenInviteFriends) {
            AddFriendsView()
        }
        .navigationDestination(isPresented: $shouldOpenFriendList) {
            FriendListView()
        }
        .navigationBarBackButtonHidden(true)
    }
}
