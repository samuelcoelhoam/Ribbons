//
//  ContentView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import SwiftUI
import Combine

struct UsualView: View {
    @State private var path = NavigationPath()
    @EnvironmentObject var casualViewModel: CasualViewModel
    @EnvironmentObject var friendRequestService: FriendRequestService

    var body: some View {
        NavigationStack(path: $path) {
            Group {
//                if !casualViewModel.hasAllowedPermissions || !casualViewModel.hasFinishedOnBoarding {
//                    PermissionsView()
//                        .onChange(of: casualViewModel.hasAllowedPermissions) { _, allowed in
//                            if allowed && casualViewModel.hasFinishedOnBoarding {
//                                path.append("friends")
//                            }
//                        }
//                } else if
                   if friendRequestService.currentInvite != nil {
                    AcceptFriendView()
                        .environmentObject(friendRequestService)
                } else {
                    ExploreView()
                }
            }
            .navigationDestination(for: String.self) { value in
                if value == "friends" {
                    AddFriendsView()
                }
            }
        }
    }
}






