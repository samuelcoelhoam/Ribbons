//
//  FriendRequestView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 28/08/25.
//

import SwiftUI

struct FriendRequestView: View {
    @StateObject private var viewModel = AddFriendsViewModel()
    
    var body: some View {
        NavigationStack {
            
            Button {
                viewModel.fetchFriendRequest()
            } label: {
                Text("reload")
            }

            
            List {
                if viewModel.friendRequests.isEmpty {
                    Text("Nenhum pedido de amizade no momento")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding()
                } else {
                    ForEach(viewModel.friendRequests, id: \.id) { request in
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Pedido de amizade")
                                    .font(.headline)
                                Text("De: \(request.fromUser.recordName)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                            
                            HStack {
                                Button {
                                    viewModel.acceptFriendRequest(request)
                                } label: {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                        .font(.title2)
                                }
                                
                                Button {
                                    viewModel.denyFriendRequest(request)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.red)
                                        .font(.title2)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Pedidos de Amizade")
            .onAppear {
                viewModel.fetchFriendRequest()
            }
        }
    }
}

#Preview {
    FriendRequestView()
}
