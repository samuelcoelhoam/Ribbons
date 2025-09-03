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
    @ObservedObject var addFriendsVM = AddFriendsViewModel()
    @EnvironmentObject var friendRequestService: FriendRequestService
    @EnvironmentObject var userRepository: UserRepository
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State var inviteURL = ""
    
    var body: some View {
        NavigationView {
            List {
                if !addFriendsVM.registeredContacts.isEmpty {
                    Section("Já estão no ribbons") {
                        ForEach(addFriendsVM.registeredContacts, id: \.userRecordID) { registeredContact in
                            Button {
                                if let currentUser = userRepository.currentUser {
                                    friendRequestService.createFriendRequest(to: registeredContact.userRecordID, from: currentUser.recordID)
                                }
                            } label: {
                                ContactCard(contact: registeredContact.contact)
                            }
                        }
                    }
                }
                
                if !addFriendsVM.unregisteredContacts.isEmpty {
                    ForEach(addFriendsVM.unregisteredContacts, id: \.id) { contact in
                        Button {
                            friendRequestService.createOpenFriendRequest { token in
                                if let token {
                                    addFriendsVM.selectedContact = contact
                                    alertMessage = "Convite criado com token: \(token)"
                                    showingAlert = true
                                } else {
                                    alertMessage = "Erro ao criar convite"
                                    showingAlert = true
                                }
                            }
                        } label: {
                            ContactCard(contact: contact)
                        }
                    }
                }
            }
            .navigationTitle("Adicionar Amigos")
            .alert("Solicitação Enviada", isPresented: $showingAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
            .sheet(item: $addFriendsVM.selectedContact) { contact in
                if let phone = contact.phoneNumbers.first?.value.stringValue {
                    SMSView(
                        recipients: [phone],
                        bodyText: "Oi, tudo bem? Vem pro ribbons comigo! ✨"
                    ).onAppear {
                        FriendRequestService.shared.createOpenFriendRequest { token in
                            guard let token else { return }
                            inviteURL = "https://ribbonsdeeplink.vercel.app/invite/\(token)"
                        }
                    }
                }
            }
        }
    }
}
