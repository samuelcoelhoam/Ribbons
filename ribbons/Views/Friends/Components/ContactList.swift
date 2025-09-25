//
//  AddFriendsView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 20/08/25.
//

import SwiftUI
import Contacts
import MessageUI


struct ContactList: View {
    @EnvironmentObject var addFriendsViewModel: AddFriendsViewModel
    @EnvironmentObject var friendRequestService: FriendRequestService
    @EnvironmentObject var userRepository: UserRepository
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State var inviteURL = ""
    
    @Binding var toast: Toast?
    
    var body: some View {
        ZStack {
            
            RoundedRectangle(cornerRadius: 20)
                .fill(.white.opacity(0.3))
            
            if addFriendsViewModel.registeredContacts.isEmpty &&
               addFriendsViewModel.unregisteredContacts.isEmpty {
                
                VStack(spacing: 12) {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .scaleEffect(1.4)
                        .foregroundStyle(.primaryText)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
            } else {
                ScrollView {
                    ZStack {
                        
                        VStack(alignment: .leading) {
//                            if !addFriendsViewModel.registeredContacts.isEmpty {
//                                Text("Friends on Ribbons")
//                                    .font(.archivo(18, weight: .semiBold))
//                                    .foregroundStyle(.accent)
//                                    .frame(maxWidth: .infinity, alignment: .leading)
//                                    .padding()
//                                
//                                ForEach(addFriendsViewModel.registeredContacts, id: \.userRecordID) { contact in
//                                    ContactCard(contact: contact.contact) {
//                                        if let currentUser = userRepository.currentUser {
//                                            friendRequestService.createFriendRequest(
//                                                to: contact.userRecordID,
//                                                from: currentUser.recordID
//                                            )
//
//                                            toast = Toast(
//                                                style: .success,
//                                                message: "You sent \(contact.contact.givenName) an invite!",
//                                                width: 260
//                                            )
//                                        }
//                                    }
//                                }
//
//                            }
                            
                            if !addFriendsViewModel.unregisteredContacts.isEmpty {
                                Text("Invite new friends")
                                    .font(.archivo(18, weight: .semiBold))
                                    .foregroundStyle(.accent)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding()
                                
                                ForEach(addFriendsViewModel.unregisteredContacts, id: \.id) { contact in
                                    ContactCard(contact: contact) {
                                        addFriendsViewModel.selectedContact = contact  // ← adicione isto
                                        friendRequestService.createOpenFriendRequest { token in
                                            if token != nil {
                                                toast = Toast(
                                                    style: .success,
                                                    message: "You sent \(contact.givenName) an invite!",
                                                    width: 250
                                                )
                                            } else {
                                                toast = Toast(
                                                    style: .error,
                                                    message: "Sorry! Could not create invite",
                                                    width: 260
                                                )
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            
            RoundedRectangle(cornerRadius: 20)
                .stroke(.white, lineWidth: 1)

        }
        .frame(height: UIScreen.main.bounds.height * 0.3)
    }
}
