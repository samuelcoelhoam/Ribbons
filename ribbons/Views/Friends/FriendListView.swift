//
//  FriendListView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 02/09/25.
//

import SwiftUI
import CloudKit

//
//  FriendListView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 02/09/25.
//

import SwiftUI
import CloudKit

struct FriendListView: View {
    @EnvironmentObject var friendRequestService: FriendRequestService
    @EnvironmentObject var userRepository: UserRepository
    @State private var friendList: [User] = []
    @State private var selectedFriend: User? = nil
    @State private var showingActions = false
    
    var body: some View {
        NavigationStack {
            
            Group {
                if friendList.isEmpty {
                    ContentUnavailableView(
                        "No friends yet.",
                        systemImage: "person.crop.circle.badge.questionmark",
                        description: Text("Add friends so you can see them here!")
                    )
                } else {
                    List(friendList, id: \.recordID) { friend in
                        FriendLongCard(friend: friend)
                            .onLongPressGesture() {
                                selectedFriend = friend
                                showingActions = true
                            }
                    }
                }
            }
            .onAppear {
                if friendList.isEmpty, let currentUserID = userRepository.currentUser?.recordID {
                    userRepository.fetchFriends(of: currentUserID) { users in
                        self.friendList = users
                    }
                }
            }
            
            .confirmationDialog("Actions to \(selectedFriend?.name ?? "Friend")", isPresented: $showingActions) {
                Button("Block", role: .destructive) {
                    if let friend = selectedFriend {
                        blockFriend(friend)
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }
    
    private func blockFriend(_ friend: User) {
        friendList.removeAll { $0.recordID == friend.recordID }
        if let currentUser = userRepository.currentUser {
            friendRequestService.removeFriend(userID: currentUser.recordID, friendID: friend.recordID)
        }
    }
}
