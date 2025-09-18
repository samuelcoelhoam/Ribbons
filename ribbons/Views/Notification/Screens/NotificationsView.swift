//
//  NotificationsView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 17/09/25.
//

import SwiftUI
import CloudKit

enum NotificationType {
    case friendshipRequest(FriendRequestNotification)
}

struct NotificationsView: View {
    @EnvironmentObject var friendRequestService: FriendRequestService
    @ObservedObject var notificationService = NotificationService()
    @State var notifications: [NotificationType] = []
    
    var body: some View {
        NavigationStack {
            VStack {
                if notifications.isEmpty {
                    Text("Nenhuma notificação ainda 🚀")
                        .foregroundStyle(.secondary)
                        .padding()
                } else {
                    List {
                        ForEach(notifications.indices, id: \.self) { index in
                            switch notifications[index] {
                            case .friendshipRequest(let request):
                                FriendRequestNotificationView(request: request)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Notificações")
            .toolbar {
                Button("Refresh") {
                    loadNotifications()
                }
            }
            .onAppear {
                loadNotifications()
                notificationService.getLastSeenDate()
            }
        }
    }
    
    private func loadNotifications() {
        notificationService.getAllNotificationables { result in
            notifications = result.compactMap { item in
                if let friendRequest = item as? FriendRequestNotification {
                    return .friendshipRequest(friendRequest)
                }
                return nil
            }
        }
        notificationService.updateLastSeenDate()
    }
}
