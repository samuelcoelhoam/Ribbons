//
//  FriendRequestNotificationView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 17/09/25.
//

import SwiftUI
import CloudKit

struct FriendRequestNotificationView: View {
    @EnvironmentObject var friendRequestService: FriendRequestService
    let request: FriendRequestNotification

    @State private var isVisible = true

    var body: some View {
        if isVisible {
            HStack(alignment: .center, spacing: 12) {
                
                // MARK: - Profile Image
                if let profilePic = request.sender.profilePic {
                    Image(uiImage: profilePic)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 50, height: 50)
                        .clipShape(Circle())
                }

                // MARK: - Name + Buttons
                VStack(alignment: .leading, spacing: 8) {
                    if let name = request.sender.name {
                        Text("**\(name)** sent a friend request.")
                            .font(.archivo(16, weight: .regular))
                            .foregroundStyle(.secondaryText)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }

                    if request.request.status == .pending {
                        HStack(spacing: 8) {
                            NavigationLink {
                                AcceptFriendView(sender: request.sender, currentInvite: request.request)
                            } label: {
                                Text("Accept")
                                    .font(.archivo(12, weight: .semiBold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule()
                                            .foregroundStyle(.primaryText)
                                    )
                            }
                            .buttonStyle(.plain)

                            Button {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    isVisible = false
                                }
                                friendRequestService.updateFriendRequest(request.request, status: .denied)
                            } label: {
                                Text("Decline")
                                    .font(.archivo(12, weight: .semiBold))
                                    .foregroundStyle(.secondaryText)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule()
                                            .foregroundStyle(.thinMaterial)
                                    )
                                    .overlay(
                                        Capsule().stroke(.offWhite, lineWidth: 1)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                // MARK: - Timestamp
                Text(request.createdAt.timeAgoDisplay())
                    .font(.archivo(12, weight: .regular))
                    .foregroundStyle(.secondaryText)
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
            .transition(.move(edge: .trailing).combined(with: .opacity))
        }
    }
}
