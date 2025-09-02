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
                    }
                    .buttonStyle(.automatic)
                    
                    
                    Button {
                        shouldOpenFriendList = true
                    } label: {
                        Text("See Friends")
                    }
                    .buttonStyle(.automatic)
                    
                }

                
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
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(selectedCategory == media ? Color.blue : Color.gray.opacity(0.2))
                                    )
                                    .foregroundColor(selectedCategory == media ? .white : .primary)
                            }
                        }
                    }
                }
                
                ScrollView {
                    if let category = selectedCategory {
                        FilterView(category: category)
                    } else {
                        FeedView()
                    }
                }
                .padding(.vertical)
                
            }
            .onAppear {
                if !didLoadFeed {
                    exploreViewModel.loadFeed()
                    didLoadFeed = true
                }
            }
        }
        .navigationDestination(isPresented: $shouldOpenInviteFriends) {
            AddFriendsView()
        }
        .navigationDestination(isPresented: $shouldOpenFriendList) {
            FriendListView()
        }
    }
}
