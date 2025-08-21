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
    
    var body: some View {
        NavigationView {
                List(addFriendsVM.contacts, id: \.identifier) { contact in
                    Button {
                        if addFriendsVM.selectedContact == nil {
                            addFriendsVM.selectedContact = contact
                        } else {
                            addFriendsVM.selectedContact = nil
                        }
                    } label: {
                        ContactCard(contact: contact)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(maxHeight: 300)
        }
        .sheet(item: $addFriendsVM.selectedContact) { contact in
            if let phone = contact.phoneNumbers.first?.value.stringValue {
                SMSView(recipients: [phone], bodyText: "Oi, tudo bem?")
            }
        }
    }
}

#Preview {
    AddFriendsView()
}
