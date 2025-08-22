//
//  AddFriendsView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 20/08/25.
//

import SwiftUI
import Contacts
import MessageUI

struct AddFriendsView: View {
    let inviteURL = URL(string: "https://ribbonsdeeplink.vercel.app/invite/jedissica")!
    
    var body: some View {
        NavigationView {
            VStack {
                ContactList()
                    .clipShape(RoundedRectangle(cornerRadius: 50))
                
                Spacer()
                                                                     
                ShareLink(item: inviteURL) {
                    Label("Share with friends", systemImage: "person.2")
                }
                .buttonStyle(.borderedProminent)
                .padding(.bottom, 50)
                
                Spacer()
            }
            .navigationTitle("Contacts")
        }
    }
}

#Preview {
    AddFriendsView()
}
