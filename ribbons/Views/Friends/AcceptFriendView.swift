//
//  FriendsView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import SwiftUI

struct AcceptFriendView: View {
    @StateObject var addFriendsViewModel = AddFriendsViewModel()
    @EnvironmentObject var friendRequestService: FriendRequestService
    @State var shouldNavigate = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                if let user = friendRequestService.currentSender,
                   let request = friendRequestService.currentInvite {
                    if let profilePic = user.profilePic {
                        Image(uiImage: profilePic)
                            .frame(width: 70, height: 70)
                            .clipShape(Circle())
                    }
                    Text("🎉 Você foi convidado por \(String(describing: user.name))")
                        .font(.title2)
                        .multilineTextAlignment(.center)
                        .padding()
                    
                    HStack {
                        Button {
                            friendRequestService.updateFriendRequest(request, status: .accepted)
                            shouldNavigate = true
                        } label: {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                                .font(.title2)
                        }
                        
                        Spacer()
                        
                        Button {
                            friendRequestService.updateFriendRequest(request, status: .denied)
                            shouldNavigate = true
                        } label: {
                            Image(systemName: "x.circle.fill")
                                .foregroundColor(.red)
                                .font(.title2)
                        }
                    }
                } else {
                    ProgressView("Carregando convite…")
                }
            }
            .navigationTitle("Convite")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(isPresented: $shouldNavigate) {
                ExploreView()
            }
        }
    }
}
