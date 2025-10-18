//
//  ContentView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import SwiftUI
import Firebase

struct RootView: View {
    @StateObject private var chatService = ChatService()
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var exploreViewModel = ExploreViewModel()
    @StateObject private var casualViewModel = CasualViewModel()
    @StateObject private var deepLinkManager = DeepLinkManager()
    @StateObject private var friendRequestService = FriendRequestService.shared
    @StateObject private var userRepository = UserRepository.shared
    @StateObject private var matchService = MatchService.shared
    @StateObject private var interestService = InterestService.shared
    @StateObject private var backgroundService = BackgroundSyncService.shared
    @StateObject private var chatListViewModel = ChatListViewModel()
    @StateObject private var chatManager = ChatManager()

    init() {
        FirebaseApp.configure()
    }

    var body: some View {
        Group {
            if authViewModel.isLoading {
                Progress()
            } else {
                if !authViewModel.hasProfile {
                    ProfileSetupView()
                } else {
                    UsualView()
                }
            }
        }
        .animation(.easeInOut, value: authViewModel.hasUserRecord)
        .animation(.easeIn, value: !authViewModel.isLoading)
        .onAppear {
            authViewModel.checkAuth()
        }
        .onOpenURL { url in
            friendRequestService.handleDeeplink(url: url)
        }
        .environmentObject(authViewModel)
        .environmentObject(exploreViewModel)
        .environmentObject(casualViewModel)
        .environmentObject(deepLinkManager)
        .environmentObject(friendRequestService)
        .environmentObject(userRepository)
        .environmentObject(interestService)
        .environmentObject(backgroundService)
        .environmentObject(chatManager)
        .environmentObject(matchService)
        .environmentObject(chatListViewModel)
        .environmentObject(chatService)
    }
}
