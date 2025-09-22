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
    @State var shouldNavigate = false
    @State var shouldGoToExplore = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                if let user = friendRequestService.currentSender,
                   let request = friendRequestService.currentInvite{
                    
                    VStack(alignment: .leading) {
                        
                        if let name = user.name{
                            Text("Accept \(name)'s invite?")
                                .font(.rowdies(38, weight: .bold))
                                .foregroundColor(.primaryText)
                                .padding(.bottom)
                            
                            Text("Your friend wants to share some of their favorites with you. Dive into \(name)’s world and have fun together!")
                                .font(.archivo(16, weight: .regular))
                                .foregroundColor(.terciaryText)
                        }
                    }
                    .padding(.horizontal, 30)
                
                
                    if let profilePic = user.profilePic {
                        Image(uiImage: profilePic)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 150, height: 150)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .padding(120)
                    }
                    

                    
                    HStack {
                        Button {
                            friendRequestService.updateFriendRequest(request, status: .denied)
                            shouldGoToExplore = true
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(.thickMaterial)
                                Text("Not")
                                    .font(.archivo(16, weight: .bold))
                                    .foregroundStyle(.primaryText)
                                    .padding()
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: 52)
                        

                        
                        Button {
                                shouldNavigate = true
                            
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(.white)
                                Text("Yes")
                                    .font(.archivo(16, weight: .bold))
                                    .foregroundStyle(.primaryText)
                                    .padding()
                                                                 
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: 52)
                    }
                    .padding(.horizontal, 30)
                    .background(
                        Image(.backgroundStandard)
                            .resizable()
                            .ignoresSafeArea()
                            .scaledToFill())
                    
                } else {
                    ProgressView()
                }
            }
        }
        .navigationDestination(isPresented: $shouldNavigate) {
            FriendshipAgreementView()
        }
        .navigationDestination(isPresented: $shouldGoToExplore) {
            RootTabView()
        }
    }
}
