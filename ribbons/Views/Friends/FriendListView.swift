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
    @State private var friendList: [User] = []
    @State private var selectedFriend: User? = nil
    @State private var showingActions = false
    
    var body: some View {
        NavigationStack {
            
            Group {
                if friendList.isEmpty {
                    ContentUnavailableView(
                        "Nenhum amigo ainda",
                        systemImage: "person.crop.circle.badge.questionmark",
                        description: Text("Adicione amigos para vê-los aqui.")
                    )
                } else {
                    List(friendList, id: \.recordID) { friend in
                        FriendLongCard(friend: friend)
                            .onLongPressGesture(minimumDuration: 1.0) {
                                selectedFriend = friend
                                showingActions = true
                            }
                    }
                }
            }
            .onAppear {
                if let currentUserID = friendRequestService.currentUser?.recordID {
                    friendRequestService.fetchFriends(of: currentUserID) { users in
                        self.friendList = users
                    }
                }
            }
            .confirmationDialog("Ações para \(selectedFriend?.name ?? "Amigo")", isPresented: $showingActions) {
                Button("Bloquear", role: .destructive) {
                    if let friend = selectedFriend {
                        blockFriend(friend)
                    }
                }
                Button("Cancelar", role: .cancel) {}
            }
        }
    }
    
    private func blockFriend(_ friend: User) {
        friendList.removeAll { $0.recordID == friend.recordID }
        if let currentUser = friendRequestService.currentUser {
            friendRequestService.removeFriend(userID: currentUser.recordID, friendID: friend.recordID)
        }
    }
}
