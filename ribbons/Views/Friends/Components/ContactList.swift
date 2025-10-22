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
    @Binding var toast: Toast?

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(.ourWhite.opacity(0.3))

            Group {
                switch addFriendsViewModel.authorizationStatus {
                case .authorized:
                    if addFriendsViewModel.registeredContacts.isEmpty &&
                        addFriendsViewModel.unregisteredContacts.isEmpty {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .scaleEffect(1.4)
                            .foregroundStyle(.primaryText)
                    } else {
                        contactScrollView
                    }

                case .denied, .restricted:
                    EmptyContactsView()

                case .notDetermined:
                    ProgressView()
                        .progressViewStyle(.circular)
                        .scaleEffect(1.4)
                        .foregroundStyle(.primaryText)

                @unknown default:
                    EmptyContactsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            RoundedRectangle(cornerRadius: 20)
                .stroke(.ourWhite, lineWidth: 1)
        }
        .frame(height: UIScreen.main.bounds.height * 0.3)
    }

    private var contactScrollView: some View {
        ScrollView {
            VStack(alignment: .leading) {
                if !addFriendsViewModel.unregisteredContacts.isEmpty {
                    Text("Invite new friends")
                        .font(.archivo(18, weight: .semiBold))
                        .foregroundStyle(.accent)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()

                    ForEach(addFriendsViewModel.unregisteredContacts, id: \.id) { contact in
                        ContactCard(contact: contact) {
                            addFriendsViewModel.selectedContact = contact
                            friendRequestService.createOpenFriendRequest { token in
                                if token != nil {
                                    toast = Toast(style: .success,
                                                  message: "You sent \(contact.givenName) an invite!",
                                                  width: 250)
                                } else {
                                    toast = Toast(style: .error,
                                                  message: "Sorry! Could not create invite",
                                                  width: 260)
                                }
                            }
                        }
                    }
                }
            }
            .padding()
        }
    }
}

struct EmptyContactsView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.crop.circle.badge.exclamationmark")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)

            Text("Contacts not available")
                .font(.archivo(18, weight: .semiBold))
                .foregroundStyle(.primaryText)

            Text("Your contacts will appear here once you allow access to them in Settings.")
                .font(.archivo(14))
                .foregroundStyle(.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
