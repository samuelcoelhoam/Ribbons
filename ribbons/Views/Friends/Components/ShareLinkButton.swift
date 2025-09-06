//
//  ShareLinkButton.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 05/09/25.
//

import SwiftUI


struct ShareLinkButton: View {
    @Binding var inviteURL: URL?
    var user: User?
    
    var body: some View {
        Group {
            if let inviteURL, let user {
                ShareLink(
                    item: inviteURL,
                    subject: Text("Join me on Ribbons!"),
                    message: Text("Let's connect! Tap the link below to join:"),
                    preview: SharePreview(
                        "Ribbons Invite",
                        image: Image(.backgroundStandard)
                    )
                ) {
                    ShareLinkCard(user: user, isLoading: false)
                }
                .buttonStyle(.plain)
            } else {
                if let user {
                    ShareLinkCard(user: user, isLoading: true)
                }
            }
        }
        .padding(.horizontal)
    }
}

private struct ShareLinkCard: View {
    let user: User
    let isLoading: Bool
    
    var body: some View {
        
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(.thinMaterial)
            
            HStack {
                if let profilePic = user.profilePic {
                    Image(uiImage: profilePic)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 60, height: 60)
                        .clipShape(Circle())
                } else {
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 60, height: 60)
                        .foregroundStyle(.gray)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Invite friends")
                        .font(.archivo(20, weight: .bold))
                        .foregroundStyle(.accent)
                    
                    if isLoading {
                        HStack(spacing: 6) {
                            ProgressView()
                                .progressViewStyle(.circular)
                            Text("Generating invite...")
                                .font(.archivo(14, weight:.regular))
                                .foregroundStyle(.terciaryText)
                        }
                    } else {
                        Text("Tap to share with your friends.")
                            .font(.archivo(14, weight:.regular))
                            .foregroundStyle(.terciaryText)
                    }
                }
                .padding(.horizontal)
                
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 30))
                    .foregroundStyle(.accent)
            }
        }
        .padding()
    }
}
