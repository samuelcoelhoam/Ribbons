//
//  HeaderMediaView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/09/25.
//

import SwiftUI
struct HeaderMediaView: View {
    var item: MediaItem
    @EnvironmentObject var userRepository: UserRepository
    
    var body: some View {
        HStack(spacing: 6) {
            NavigationLink {
                ProfileView(user: item.owner, profileViewModel: ProfileViewModel())
            } label: {
                if let profilePic = item.owner?.profilePic {
                    Image(uiImage: profilePic)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 25, height: 25)
                        .clipShape(Circle())
                        .accessibilityLabel("\(item.owner?.name ?? "The user's") profile picture")
                        .accessibilityHint("Touch to see profile")
                } else {
                    Image(systemName: "person.circle.fill")
                        .foregroundStyle(.pink)
                        .frame(width: 25, height: 25)
                }

                if let owner = item.owner {
                    let isCurrentUser = owner.recordID.recordName == userRepository.currentUser?.recordID.recordName
                    let displayName = isCurrentUser ? NSLocalizedString("you_text", comment: "Current user display name") : owner.name ?? NSLocalizedString("unknown_text", comment: "Unknown user")

                    
                    Text("**\(displayName)** \(item.category.action)")
                        .font(.archivo(14, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            if let service = item.service {
                Image("\(service)")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .onTapGesture {
                        if let link = item.link {
                            if let url = URL(string: link) {
                                UIApplication.shared.open(url)
                            }
                        }
                    }
                    .accessibilityLabel("\(service.displayName) icon")
                    .accessibilityHint("Touch to go.")
            }
        }
        .frame(maxWidth: .infinity)
    }
}
