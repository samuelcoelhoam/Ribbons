//
//  FriendRequestNotificationView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 17/09/25.
//

import SwiftUI

struct FriendRequestNotificationView: View {
    @EnvironmentObject var friendRequestService : FriendRequestService
    let request: FriendRequestNotification
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(request.title)
                    .font(.headline)
                Text(request.subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text(request.createdAt.formatted(date: .abbreviated, time: .shortened))
                .font(.caption)
                .foregroundColor(.gray)

            if request.request.status == .pending {
                    Button {
                        friendRequestService.updateFriendRequest(request.request, status: .accepted)
                    } label: {
                        CircleIcon(systemName: "checkmark.seal.fill")
                    }
                 }
            }
        }
    }

