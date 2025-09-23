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
                
                VStack(spacing: 12) {
                    if let user = effectiveSender,
                       let request = effectiveInvite {
                        
                        VStack(alignment: .leading) {
                            if let name = user.name {
                                Text("Accept \(name)'s invite?")
                                    .font(.rowdies(38, weight: .bold))
                                    .foregroundColor(.primaryText)
                                    .padding(.bottom)
                                
                                Text("Your friend wants to share some of their favorites with you. Dive into \(name)'s world and have fun together!")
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
                        } else {
                            
                            Image(systemName: "person.crop.square.fill")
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
                        
                    } else {
                        ProgressView()
                            .onAppear{
                                print("trying something here")
                            }
                    }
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

#Preview {
    // Mock user
    let mockUser = User(
        userId: CKRecord.ID().recordName,
        email: "test@example.com",
        name: "Sabrina",
        profilePic: UIImage(systemName: "person.crop.square.fill"),
        interests: []
    )
    
    // Mock CKRecord.Reference (usa record "dummy")
    let dummyRecord = CKRecord(recordType: "User")
    let fromUserRef = CKRecord.Reference(record: dummyRecord, action: .none)
    let toUserRef = CKRecord.Reference(record: dummyRecord, action: .none)
    
    // Mock request
    let mockRequest = FriendRequest(
        id: CKRecord.ID(),
        fromUser: fromUserRef,
        toUser: toUserRef,
        date: Date(),
        status: .pending,
        inviteToken: "mockToken123"
    )
    
    // Mock service
    let mockService = FriendRequestService(currentSender: mockUser, currentInvite: mockRequest)
    
    
    AcceptFriendView()
        .environmentObject(mockService) // Use o mockService em vez do shared
}
