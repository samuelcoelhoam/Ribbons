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
                        .accessibilityLabel("\(request.sender.name ?? "User")'s profile picture")
                }

                // MARK: - Name + Buttons
                VStack(alignment: .leading, spacing: 8) {
                    if let name = request.sender.name {
                        Text("**\(name)** sent a friend request.")
                            .font(.archivo(16, weight: .regular))
                            .foregroundStyle(.secondaryText)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                            .accessibilityLabel("\(name) sent a friend request")
                    }

                    if request.request.status == .pending {
                        HStack(spacing: 8) {
                            NavigationLink {
                                AcceptFriendView(sender: request.sender, currentInvite: request.request)
                            } label: {
                                Text("Accept")
                                    .font(.archivo(12, weight: .semiBold))
                                    .foregroundStyle(.ourWhite)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule()
                                            .foregroundStyle(.primaryText)
                                    )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Accept friend request from \(request.sender.name ?? "user")")
                            .accessibilityHint("Double tap to view and accept the friend request")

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
                            .accessibilityLabel("Decline friend request from \(request.sender.name ?? "user")")
                            .accessibilityHint("Double tap to decline and remove this request")
                        }
                        .accessibilityElement(children: .contain)
                        .accessibilityLabel("Friend request actions")
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
                .accessibilityLabel(createContentAccessibilityLabel())

                // MARK: - Timestamp
                Text(request.createdAt.timeAgoDisplay())
                    .font(.archivo(12, weight: .regular))
                    .foregroundStyle(.secondaryText)
                    .accessibilityLabel("Received \(request.createdAt.timeAgoDisplay())")
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
            .transition(.move(edge: .trailing).combined(with: .opacity))
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Friend request notification")
            .accessibilityHint("Pending friend request waiting for your response")
        }
    }
    
    private func createContentAccessibilityLabel() -> String {
        var label = ""
        
        if let name = request.sender.name {
            label += "\(name) sent a friend request. "
        }
        
        if request.request.status == .pending {
            label += "Request is pending your response."
        }
        
        return label
    }
}
