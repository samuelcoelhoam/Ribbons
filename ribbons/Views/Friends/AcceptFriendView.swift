//
//  FriendsView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import SwiftUI

struct AcceptFriendView: View {
    @StateObject var addFriendsViewModel: AddFriendsViewModel
    @ObservedObject var friendRequestService = FriendRequestService.shared
    
    @State var url: URL
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                if let user = friendRequestService.currentSender, let request = friendRequestService.currentInvite {
                    Text("🎉 Você foi convidado por \(user)")
                        .font(.title2)
                        .multilineTextAlignment(.center)
                        .padding()
                    
                    
                    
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
            .navigationTitle("Convite")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                friendRequestService.handleDeeplink(url: url)
            }
        }
    }
}
