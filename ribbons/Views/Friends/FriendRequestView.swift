//
//  FriendRequestView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 28/08/25.
//

import SwiftUI

struct FriendRequestView: View {
    @StateObject var addFriendsViewModel: AddFriendsViewModel
    @ObservedObject var friendRequestService = FriendRequestService.shared
    
    @State var url: URL
    
    var body: some View {
        NavigationStack {
            
            Button {
                friendRequestService.fetchFriendRequest()
            } label: {
                Text("reload")
            }

            
            List {
                if friendRequestService.friendRequests.isEmpty {
                    Text("Nenhum pedido de amizade no momento")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding()
                } else {
                    ForEach(Array(friendRequestService.requests), id: \.key) { request, user in
                        VStack(alignment: .leading) {
                            Text("Pedido de amizade")
                                .font(.headline)
                            Text("De: \(user.name ?? "Usuário desconhecido")")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        HStack {
                            Button {
                                friendRequestService.updateFriendRequest(request, status: .accepted)
                            } label: {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                    .font(.title2)
                            }
                        }
                    }


                }
            }
            .navigationTitle("Pedidos de Amizade")
            .onAppear {
                friendRequestService.handleDeeplink(url: url)
                friendRequestService.fetchFriendRequest()
            }
        }
    }
}
