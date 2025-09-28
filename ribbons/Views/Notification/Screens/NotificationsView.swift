//
//  NotificationsView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 17/09/25.
//

import Foundation
import SwiftUI
import CloudKit

struct NotificationsView: View {
    @EnvironmentObject var friendRequestService: FriendRequestService
    @ObservedObject var notificationService = NotificationService()
    
    @State private var notifications: [any NotificationItem] = []
    @State private var selectedType: NotificationType = .all
    @State private var isLoading = true
    
    @Environment(\.sizeCategory) var sizeCategory
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Image(.backgroundStandard)
                .resizable()
                .ignoresSafeArea()
                .scaledToFill()
            
            NavigationStack {
                VStack(alignment: .center, spacing: 20) {
                    
                    // Header
                    ZStack(alignment: .leading) {
                        BackButton()
                            .padding(.leading)
                        
                        HStack {
                            Spacer()
                            Text("Notifications")
                                .font(.archivo(17, weight: .semiBold))
                                .foregroundColor(.secondaryText)
                            Spacer()
                        }
                    }
                    .padding(.top, 60)
                    .padding(.bottom, 20)
                    
                    
                    if isLoading {
                        Spacer()
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .secondaryText))
                        Spacer()
                    } else if notifications.isEmpty {
                        Spacer()
                        ContentUnavailableView {
                            Label {
                                Text("No notifications")
                                    .font(.archivo(16, weight: .semiBold))
                                    .foregroundColor(.secondaryText)
                            } icon: {
                                Image(systemName: "bell.slash")
                                    .foregroundColor(.secondaryText)
                            }
                        } description: {
                            Text("You don’t have any notifications yet.")
                                .foregroundColor(.secondaryText.opacity(0.8))
                        }
                        Spacer()
                    } else {
                        
                        if sizeCategory > .large {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(NotificationType.allCases) { type in
                                        buttonFor(type)
                                    }
                                }
                                .padding(.horizontal, 16)
                            }
                        } else {
                            HStack(spacing: 10) {
                                ForEach(NotificationType.allCases) { type in
                                    buttonFor(type)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                        
                        let filtered = filteredNotifications()
                        
                        if filtered.isEmpty {
                            ContentUnavailableView {
                                Label {
                                    Text("No notifications of this type")
                                        .font(.archivo(15, weight: .medium))
                                        .foregroundColor(.secondaryText)
                                } icon: {
                                    Image(systemName: "tray")
                                        .foregroundColor(.secondaryText)
                                }
                            } description: {
                                Text("Try selecting another filter.")
                                    .foregroundColor(.secondaryText.opacity(0.8))
                            }
                            Spacer()
                        } else {
                            ScrollView {
                                LazyVStack(spacing: 16) {
                                    ForEach(filtered.indices, id: \.self) { index in
                                        VStack(spacing: 0) {
                                            switch filtered[index] {
                                            case let request as FriendRequestNotification:
                                                FriendRequestNotificationView(request: request)
                                            case let match as MatchNotification:
                                                MatchNotificationView(match: match)
                                            default:
                                                EmptyView()
                                            }
                                        }
                                        .padding(.horizontal, 16)
                                    }
                                }
                                .animation(.snappy, value: selectedType)
                                .padding(.vertical, 16)
                            }
                            .refreshable {
                                loadNotifications()
                            }
                        }
                    }
                }
                .onAppear {
                    loadNotifications()
                }
            }
            .navigationBarBackButtonHidden()
        }
    }
    
    private func filteredNotifications() -> [any NotificationItem] {
        guard selectedType != .all else {
            return notifications
        }
        
        return notifications.filter { notification in
            switch (selectedType, notification) {
            case (.friendshipRequest, is FriendRequestNotification):
                return true
            case (.match, is MatchNotification):
                return true
            default:
                return false
            }
        }
    }
    
    private func loadNotifications() {
        isLoading = true
        notificationService.getAllNotificationables { result in
            notifications = result.compactMap { item in
                if let friendRequest = item as? FriendRequestNotification {
                    return friendRequest
                } else if let match = item as? MatchNotification {
                    return match
                }
                return nil
            }
            isLoading = false
        }
        notificationService.updateLastSeenDate()
    }
    
    private func buttonFor(_ type: NotificationType) -> some View {
        Button {
            selectedType = type
        } label: {
            Text(type.title)
                .font(.archivo(16, weight: .medium))
                .foregroundStyle(selectedType == type ? Color.white : Color.gray.opacity(0.9))
                .padding(.horizontal, 30)
                .padding(.vertical, 8)
                .background(
                    Capsule().fill(selectedType == type ? Color.primaryText : Color.white.opacity(0.3))
                )
                .overlay(
                    Capsule().stroke(.offWhite, lineWidth: 1.5)
                )
        }
    }
}
