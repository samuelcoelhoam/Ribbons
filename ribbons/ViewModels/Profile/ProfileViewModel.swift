//
//  ProfileViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 17/09/25.
//

import Foundation

class ProfileViewModel: ObservableObject {
    var firebase = FirebaseService()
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
    
    @MainActor func blockFriend(_ friend: User) {
        if let currentUser = userRepository?.currentUser, let service = friendRequestService {
            service.removeFriend(userID: currentUser.recordID, friendID: friend.recordID)
            firebase.deleteAllChatsWithFriend(forUserId: currentUser.recordID.recordName, forFriendID: friend.userId)
            
            if let userRepository = userRepository {
                userRepository.refreshFriends { success in
                    if success {
                        print("Amigos atualizados com sucesso")
                    }
                }
            }
            
        }
    }
    
    @MainActor func blockFriendAsync(_ friend: User) async throws {
        try await withCheckedThrowingContinuation { continuation in
            if let currentUser = userRepository?.currentUser, let service = friendRequestService {
                service.removeFriend(userID: currentUser.recordID, friendID: friend.recordID)
                firebase.deleteAllChatsWithFriend(forUserId: currentUser.recordID.recordName, forFriendID: friend.userId)
                
                userRepository?.refreshFriends { success in
                    if success {
                        continuation.resume()
                    } else {
                        continuation.resume(throwing: NSError(domain: "BlockFriend", code: -1))
                    }
                }
            } else {
                continuation.resume(throwing: NSError(domain: "BlockFriend", code: -2))
            }
        }
    }
    
}
