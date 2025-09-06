//
//  FriendsView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import SwiftUI
import CloudKit

struct AcceptFriendView: View {
    @EnvironmentObject var friendRequestService: FriendRequestService
    @State var shouldTransition = false
    @State var shouldNavigate = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack {
                    VStack(alignment: .leading) {
                        
                        if let user = friendRequestService.currentSender{
                            
                            if let name = user.name {
                                Text("Friendship Agreement")
                                    .font(.rowdies(26, weight: .bold))
                                    .foregroundColor(.primaryText)
                                    .padding(.bottom)
                                
                                
                                Text("I, \(name), promise to share with you a little piece of what makes me happy: my favorite songs, funny videos, fun games, and amazing books, so we can laugh, get inspired, and create special moments together.")
                                    .font(.archivo(16, weight: .medium))
                                    .foregroundColor(.secondaryText)
                            }
                            
                        }
                        
                        Spacer()
                    }
                    .padding(.horizontal, 30)
                    .padding(.vertical, 200)
                    
                    
                Text("Tap and hold your fingerprint to confirm")
                        .font(.archivo(16, weight: .regular))
                        .foregroundColor(.terciaryText)
                        .padding()
                }
                .overlay(
                    ZStack {
                        DigitalButton {
                            if let request = friendRequestService.currentInvite {
                                   friendRequestService.updateFriendRequest(request, status: .accepted)
                                shouldTransition = true
                               }
                        }
                            .offset(y: UIScreen.main.bounds.midY - 230)
                    }
                )
            }
            .background(
                Image(.backgroundStandard)
                    .resizable()
                    .ignoresSafeArea()
                    .scaledToFill()
            )
        }
        .navigationDestination(isPresented: $shouldTransition) {
            EmptyView()
        }
        
        .navigationDestination(isPresented: $shouldNavigate) {
            ExploreView()
        }
    }
}
