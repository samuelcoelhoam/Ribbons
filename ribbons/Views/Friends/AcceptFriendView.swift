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
    
    var sender: User?
    var currentInvite: FriendRequest?
    
    private var effectiveSender: User? {
        sender ?? friendRequestService.currentSender
    }
    
    private var effectiveInvite: FriendRequest? {
        currentInvite ?? friendRequestService.currentInvite
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background image
                Image(.backgroundStandard)
                    .resizable()
                    .ignoresSafeArea()
                    .scaledToFill()
                    .accessibilityHidden(true)
                
                VStack(spacing: 12) {
                    if let user = effectiveSender,
                       let request = effectiveInvite {
                        
                        VStack(alignment: .leading) {
                            if let name = user.name {
                                Text("Accept \(name)'s invite?")
                                    .font(.rowdies(38, weight: .bold))
                                    .foregroundColor(.primaryText)
                                    .padding(.bottom)
                                    .accessibilityAddTraits(.isHeader)
                                    .accessibilityLabel("Accept \(name)'s friend invite?")
                                
                                Text("Your friend wants to share some of their favorites with you. Dive into \(name)'s world and have fun together!")
                                    .font(.archivo(16, weight: .regular))
                                    .foregroundColor(.terciaryText)
                                    .accessibilityLabel("Your friend \(name) wants to share some of their favorites with you. Dive into their world and have fun together!")
                            }
                        }
                        .padding(.horizontal, 30)
                        .accessibilityElement(children: .contain)
                        .accessibilityLabel("Friend invitation details")
                        
                        if let profilePic = user.profilePic {
                            Image(uiImage: profilePic)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 150, height: 150)
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                                .padding(120)
                                .accessibilityLabel("\(user.name ?? "Friend")'s profile picture")
                        } else {
                            Image(systemName: "person.crop.square.fill")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 150, height: 150)
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                                .padding(120)
                                .accessibilityLabel("Default profile picture")
                                .accessibilityHint("Friend has no profile picture set")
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
                            .accessibilityLabel("Decline friend request")
                            .accessibilityHint("Double tap to decline the friend invitation")
                            
                            Button {
                                shouldNavigate = true
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(.ourWhite)
                                    Text("Yes")
                                        .font(.archivo(16, weight: .bold))
                                        .foregroundStyle(.primaryText)
                                        .padding()
                                }
                            }
                            .frame(maxWidth: .infinity, maxHeight: 52)
                            .accessibilityLabel("Accept friend request")
                            .accessibilityHint("Double tap to accept the friend invitation and continue to agreement")
                        }
                        .padding(.horizontal, 30)
                        .accessibilityElement(children: .contain)
                        .accessibilityLabel("Friend request action buttons")
                        
                    } else {
                        ProgressView()
                            .accessibilityLabel("Loading friend request")
                    }
                }
                .accessibilityElement(children: .contain)
                .accessibilityLabel("Friend invitation screen")
            }
            .navigationDestination(isPresented: $shouldNavigate) {
                FriendshipAgreementView()
            }
            .navigationDestination(isPresented: $shouldGoToExplore) {
                RootTabView()
            }
        }
    }
}
