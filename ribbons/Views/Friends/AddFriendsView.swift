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
    @ObservedObject var authViewModel: AuthViewModel
    let inviteURL : URL
    
    init(authViewModel: AuthViewModel) {
        self.authViewModel = authViewModel
        self.inviteURL = URL(string: "https://ribbonsdeeplink.vercel.app/invite/\(String(describing: authViewModel.userId))")!
    }
    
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
