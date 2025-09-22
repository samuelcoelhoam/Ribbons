//
//  FriendRequestView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 28/08/25.
//

//import SwiftUI
//
//struct FriendRequestView: View {
//    @EnvironmentObject var addFriendsViewModel: AddFriendsViewModel
//    @EnvironmentObject var friendRequestService: FriendRequestService
//    
//    var body: some View {
//        NavigationStack {
//            
//            Button {
//                friendRequestService.fetchFriendRequest()
//            } label: {
//                Text("reload")
//            }
//
//            
//            List {
//                if friendRequestService.friendRequests.isEmpty {
//                    Text("No Friend Requests yet.")
//                        .foregroundStyle(.secondary)
//                        .frame(maxWidth: .infinity, alignment: .center)
//                        .padding()
//                } else {
//                    ForEach(Array(friendRequestService.requests), id: \.key) { request, user in
//                        VStack(alignment: .leading) {
//                            Text("Friend Requests")
//                                .font(.headline)
//                            Text("De: \(user.name ?? "Usuário desconhecido")")
//                                .font(.subheadline)
//                                .foregroundStyle(.secondary)
//                        }
//
//                        HStack {
//                            Button {
//                                friendRequestService.updateFriendRequest(request, status: .accepted)
//                            } label: {
//                                Image(systemName: "checkmark.circle.fill")
//                                    .foregroundColor(.green)
//                                    .font(.title2)
//                            }
//                        }
//                    }
//
//
//                }
//            }
//            .navigationTitle("Friend Requests")
//        }
//    }
//}
