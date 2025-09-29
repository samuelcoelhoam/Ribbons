//
//  FriendshipAgreementView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 06/09/25.
//

import SwiftUI

struct FriendshipAgreementView: View {
    @EnvironmentObject var friendRequestService: FriendRequestService
    @EnvironmentObject var userRepository: UserRepository
    @State var shouldTransition = false
    @State var shouldNavigate = false
    @Environment(\.dismiss) private var dismiss
    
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
                VStack {
                    VStack(alignment: .leading) {
                        BackButton()
                            .padding(.bottom, 15)
                            .accessibilityLabel("Back button")
                            .accessibilityHint("Double tap to go back")
                        
                        if let user = effectiveSender,
                           let name = user.name {
                            
                            Spacer()
                            
                            Text("Friendship Agreement")
                                .font(.rowdies(26, weight: .bold))
                                .foregroundColor(.primaryText)
                                .padding(.bottom)
                                .accessibilityAddTraits(.isHeader)
                                .accessibilityLabel("Friendship Agreement")
                            
                            Text("I, \(name), promise to share with you a little piece of what makes me happy: my favorite songs, funny videos, fun games, and amazing books, so we can laugh, get inspired, and create special moments together.")
                                .font(.archivo(16, weight: .medium))
                                .foregroundColor(.secondaryText)
                                .accessibilityLabel("Friendship promise from \(name): I promise to share with you a little piece of what makes me happy: my favorite songs, funny videos, fun games, and amazing books, so we can laugh, get inspired, and create special moments together.")
                            
                            Spacer()
                        }
                        
                        Spacer()
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 40)
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel("Friendship agreement content")
                    
                    Text("Tap and hold your fingerprint to confirm")
                        .font(.archivo(16, weight: .regular))
                        .foregroundColor(.terciaryText)
                        .padding()
                        .accessibilityLabel("Instructions: Tap and hold your fingerprint to confirm the friendship agreement")
                }
                .overlay(
                    ZStack {
                        DigitalButton {
                            if let request = effectiveInvite {
                                friendRequestService.updateFriendRequest(request, status: .accepted)
                                userRepository.refreshFriends()
                                shouldTransition = true
                            }
                        }
                        .accessibilityLabel("Fingerprint confirmation button")
                        .accessibilityHint("Double tap and hold to accept the friendship agreement")
                        .offset(y: UIScreen.main.bounds.midY - 230)
                    }
                )
            }
            .background(
                Image(.backgroundStandard)
                    .resizable()
                    .ignoresSafeArea()
                    .scaledToFill()
                    .accessibilityHidden(true)
            )
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Friendship Agreement Screen")
        }
        .navigationDestination(isPresented: $shouldTransition) {
            ContractSignedView()
                .transition(.blurReplace())
                .navigationBarBackButtonHidden()
        }
        .navigationDestination(isPresented: $shouldNavigate) {
            RootTabView()
        }
        .navigationBarBackButtonHidden()
    }
}
