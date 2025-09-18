//
//  NotificationModels.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 17/09/25.
//

import Foundation
import CloudKit

struct FriendRequestNotification: NotificationItem {
    var category: NotificationCategory = .friendshipRequest
    let request: FriendRequest
    let sender: User
    var createdAt: Date { request.date }
    var id: String { request.id.recordName }
    var isNew: Bool {
        if let lastSeen = NotificationService.shared.getLastSeenDate() {
            return createdAt > lastSeen
        }
        return true
    }
    var title: String { "Someone sent you a friednship request!" }
    var subtitle: String { "\(sender.name ?? "Someone") wants to be your friend." }
}


enum NotificationCategory {
    case match
    case friendshipRequest
}

protocol NotificationItem: Identifiable, Hashable {
    var id: String { get }
    var category: NotificationCategory { get }
    var isNew: Bool { get }
    var createdAt: Date { get }
    var title: String { get }
    var subtitle: String { get }
}
