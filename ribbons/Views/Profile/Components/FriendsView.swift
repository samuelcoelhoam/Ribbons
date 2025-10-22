//
//  FriendsView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/10/25.
//

import SwiftUI

struct FriendsView: View {
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @EnvironmentObject var friendRequestService: FriendRequestService
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
            ZStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 15) {
                        NavigationLink {
                            AddFriendsView()
                        } label: {
                            HStack(spacing: 10) {
                                CircleIcon(image: Image(systemName: "person.fill.badge.plus"), size: 24, frameSize: 50)
                                    .foregroundStyle(.secondaryText)
                                
                                Text("Add Friends")
                                    .foregroundStyle(.secondaryText)
                                    .font(.archivo(16, weight: .semiBold))
                                
                                Spacer()
                            }
                        }
                        .padding(.horizontal)

                        
                        
                        ForEach (userRepository.friends) { friend in
                            NavigationLink {
                                ProfileView(user: friend, profileViewModel: ProfileViewModel())
                            } label: {
//                                UserListItem(user: friend)
                                Text(" ")
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .background(.clear)
        }
    }


#Preview {
    FriendsView()
}
