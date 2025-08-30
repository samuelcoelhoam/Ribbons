//
//  ContentView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import SwiftUI
struct RootView: View {
    @StateObject private var authViewModel: AuthViewModel
    @StateObject private var exploreViewModel: ExploreViewModel

    init() {
        let authVM = AuthViewModel()
        _authViewModel = StateObject(wrappedValue: authVM)
        _exploreViewModel = StateObject(wrappedValue: ExploreViewModel(authViewModel: authVM))
    }

    var body: some View {
        Group {
            if authViewModel.isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
            } else {
                let hasProfile = authViewModel.checkProfile()
//
//                if hasProfile && authViewModel.wasInvitedByFriend {
//                    AcceptFriendView(authViewModel: authViewModel, exploreViewModel: exploreViewModel)
//                }
                if hasProfile && !authViewModel.hasAllowedPermissions {
                    PermissionsView(authViewModel: authViewModel)
                }
                else if hasProfile && authViewModel.didFinishPermissions {
                    SuccessfulConnectionView(authViewModel: authViewModel, exploreViewModel: exploreViewModel)
                }
                else if hasProfile && authViewModel.hasAllowedPermissions{
                    ExploreView(exploreViewModel: exploreViewModel)
                }
                else {
                    ProfileSetupView(authViewModel: authViewModel)
                }

            }
        }
        .animation(.easeInOut, value: authViewModel.hasUserRecord)
        .animation(.easeIn, value: !authViewModel.isLoading)
        .onAppear {
            authViewModel.checkAuth()
        }
    }
}
