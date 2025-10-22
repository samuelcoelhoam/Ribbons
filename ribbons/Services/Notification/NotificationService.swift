//
//  NotificationService.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 17/09/25.
//

import Foundation
import os

@MainActor
class NotificationService: ObservableObject {
    
    static let shared = NotificationService()
    
    
    @Published var friendService = FriendRequestService.shared
    @Published var matchService = MatchService.shared
    
    @Published var notificationables: [any NotificationItem] = []
    
    private let log = Logger()
    
    // puxar friend request e sort por data
    @MainActor func getAllNotificationables(completion: @escaping ([any NotificationItem]) -> Void) {
        log.info("getAllNotificationables() -> Iniciando getAllNotificationables")
        
        var allNotifications: [any NotificationItem] = []
        let group = DispatchGroup()
        
        group.enter()
        friendService.fetchFriendRequest { notificationables in
            allNotifications.append(contentsOf: notificationables)
            group.leave()
        }
        
        group.enter()
        matchService.fetchMatchesAsNotification { result in
            switch result {
            case .success(let matches):
                allNotifications.append(contentsOf: matches)
            case .failure(let error):
                self.log.error("getAllNotificationables() -> Error: \(error.localizedDescription)")
            }
            group.leave()
        }
        
        group.notify(queue: .main) {
            let sorted = allNotifications.sorted { $0.createdAt > $1.createdAt }
            self.log.info("getAllNotificationables() -> Notifications carregadas. Total: \(sorted.count)")
            completion(sorted)
        }
    }


    
    func updateLastSeenDate() {
        let now = Date()
        UserDefaults.standard.set(now, forKey: "lastSeenDate")
        log.info("getAllNotificationables() ->  Last seen date atualizado: \(String(describing: now), privacy: .public)")
    }

    func getLastSeenDate() -> Date? {
        let date = UserDefaults.standard.object(forKey: "lastSeenDate") as? Date
        log.info("getAllNotificationables() ->  Last seen date recuperado: \(String(describing: date), privacy: .public)")
        return date
    }
}
