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
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            List {
                if !addFriendsVM.registeredContacts.isEmpty {
                    Section("Já estão no ribbons") {
                        ForEach(addFriendsVM.registeredContacts, id: \.userRecordID) { registeredContact in
                            Button {
                                addFriendsVM.sendFriendRequest(to: registeredContact.userRecordID)
                            } label: {
                                ContactCard(contact: registeredContact.contact)
                            }
                        }
                    }
                }
                
                if !addFriendsVM.unregisteredContacts.isEmpty {
                    Section("Convide para o ribbons") {
                        ForEach(addFriendsVM.unregisteredContacts, id: \.identifier) { contact in
                            Button {
                                addFriendsVM.selectedContact = contact
                            } label: {
                                ContactCard(contact: contact)
                            }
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
                    )
                }
            }
        }
    }
}
