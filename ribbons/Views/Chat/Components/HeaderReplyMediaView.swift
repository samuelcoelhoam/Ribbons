//
//  HeaderMediaView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 09/10/25.
//


import SwiftUI
struct HeaderReplyMediaView: View {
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
                        .frame(width: 18, height: 18)
                        .clipShape(Circle())
                        .accessibilityLabel("\(item.owner?.name ?? "The user's") profile picture")
                        .accessibilityHint("Touch to see profile")
                } else {
                    Image(systemName: "person.circle.fill")
                        .foregroundStyle(.pink)
                        .frame(width: 18, height: 18)
                }

                if let owner = item.owner {
                    let isCurrentUser = owner.recordID.recordName == userRepository.currentUser?.recordID.recordName
                    let displayName = isCurrentUser ? "You" : owner.name ?? "Unknown"
                    
                    Text("**\(displayName)** \(item.category.action)")
                        .font(.archivo(10, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            if let service = item.service {
                Image("\(service)")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 18, height: 18)
                    .onTapGesture {
                        if let url = URL(string: service.link) {
                            UIApplication.shared.open(url)
                        }
                    }
                    .accessibilityLabel("\(service.displayName) icon")
                    .accessibilityHint("Touch to go.")
            }
        }
        .padding(.horizontal, 9)
        .padding(.top, 9)
    }
}
