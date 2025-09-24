//
//  ContentView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import SwiftUI
import Combine

struct UsualView: View {
    @EnvironmentObject var casualViewModel: CasualViewModel
    @EnvironmentObject var friendRequestService: FriendRequestService
    @EnvironmentObject var userRepository: UserRepository
    
    @State private var hasTriedLoading = false

    var body: some View {
        Group {
            if userRepository.isLoadingUser && !hasTriedLoading {
                ProgressView("Loading...")
                    .onAppear {
                        loadUser()
                    }
            } else if userRepository.currentUser == nil {
                ProgressView("Loading user...")
                    .onAppear {
                        if !hasTriedLoading {
                            loadUser()
                        }
                    }
            } else if !casualViewModel.hasAllowedPermissions || !casualViewModel.hasFinishedOnBoarding {
                PermissionsView()
            } else if friendRequestService.currentInvite != nil {
                AcceptFriendView()
                    .environmentObject(friendRequestService)
            } else if !casualViewModel.hasAddedFriends {
                AddFriendsView()
                    .onDisappear {
                        casualViewModel.completeAddFriends()
                    }
            } else {
                RootTabView()
            }
        }
        .onAppear {
            if userRepository.currentUser == nil && !hasTriedLoading {
                loadUser()
            }
        }
    }
    
    private func loadUser() {
        hasTriedLoading = true
        userRepository.ensureUser { _ in }
    }
}
