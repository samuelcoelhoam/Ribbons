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
}


struct MatchNotification: NotificationItem {
    var category: NotificationCategory = .match
    let match: Match
    let friend: User
    var createdAt: Date { Date() }
    var id: String { match.id.uuidString }
    var isNew: Bool {
        if let lastSeen = NotificationService.shared.getLastSeenDate() {
            return createdAt > lastSeen
        }
        return true
    }
    var title: String { "Someone sent you a friednship request!" }
    
    init(category: NotificationCategory, match: Match, friend: User) {
        self.category = category
        self.match = match
        self.friend = friend
    }
    
    static func == (lhs: MatchNotification, rhs: MatchNotification) -> Bool {
        lhs.id == rhs.id
    }
}


enum NotificationCategory {
    case match
    case friendshipRequest
}

protocol NotificationItem: Identifiable {
    var id: String { get }
    var category: NotificationCategory { get }
    var isNew: Bool { get }
    var createdAt: Date { get }
    var title: String { get }
}

enum NotificationType: CaseIterable, Identifiable {
    case all
    case friendshipRequest
    case match
    
    var id: Self { self }
    
    var title: String {
        switch self {
        case .all:
            return NSLocalizedString("notification_all", comment: "All notifications")
        case .friendshipRequest:
            return NSLocalizedString("notification_friendshipRequest", comment: "Friendship requests")
        case .match:
            return NSLocalizedString("notification_match", comment: "Matches")
        }
    }
}
