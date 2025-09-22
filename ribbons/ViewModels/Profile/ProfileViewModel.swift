//
//  ProfileViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 17/09/25.
//

import Foundation

class ProfileViewModel: ObservableObject {
    
    @Published var userRepository: UserRepository?
    @Published var friendRequestService: FriendRequestService?
    
    init(userRepository: UserRepository, friendRequestService: FriendRequestService) {
        self.userRepository = userRepository
        self.friendRequestService = friendRequestService
    }
    
    init() {
        
    }
    
    func configure(userRepository: UserRepository, friendRequestService: FriendRequestService) {
        self.userRepository = userRepository
        self.friendRequestService = friendRequestService
    }
    
    func blockFriend(_ friend: User) {
        if let currentUser = userRepository?.currentUser, let service = friendRequestService {
            service.removeFriend(userID: currentUser.recordID, friendID: friend.recordID)
        }
    }
    
}
