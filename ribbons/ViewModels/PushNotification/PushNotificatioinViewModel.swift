//
//  PushNotificatioinViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 12/09/25.
//

import Foundation
import CloudKit
import UserNotifications
import UIKit

class PushNotificatioinViewModel: ObservableObject {
    
    
    func requestNotificationPermission() {
        
        let options: UNAuthorizationOptions = [.alert, .sound, .badge]
        UNUserNotificationCenter.current().requestAuthorization(options: options) { succes, error in
            
            if let error = error {
                print(error.localizedDescription)
            } else if succes {
                print("notification permission success!")
                
                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                    self.subscribeToNotifications()
                }
                
            } else {
                print("notification permission error")
            }
        }
            
    }
    
    @MainActor func subscribeToNotifications() {
        subscribeToRequestNotifications()
        subscribeToMatchNotifications()
    }
    
    @MainActor func subscribeToRequestNotifications() {
        
        guard let user = UserRepository.shared.currentUser else {return}
        
        let predicate = NSPredicate(format: "toUser == %@", CKRecord.Reference(recordID: user.recordID, action: .none))
        
        let subscription = CKQuerySubscription(recordType: "FriendRequests", predicate: predicate, subscriptionID: "new_request", options: .firesOnRecordCreation)
        
        let notification = CKSubscription.NotificationInfo()
        notification.title = "You have a new friendship requests"
        notification.alertBody = "Someone wants to connect!"
        notification.soundName = "default"
        
        subscription.notificationInfo = notification
        
        CKContainer.default().publicCloudDatabase.save(subscription) {subscription, error in
            if let error = error {
                print(error.localizedDescription)
            } else {
                print("successfully subscribed to notification")
            }
            
        }
        
    }
    
    @MainActor func subscribeToMatchNotifications() {
        
        guard let user = UserRepository.shared.currentUser else {return}
        
        let predicate = NSPredicate(format: "users CONTAINS %@", CKRecord.Reference(recordID: user.recordID, action: .none))
        
        let subscription = CKQuerySubscription(recordType: "Match", predicate: predicate, subscriptionID: "new_match", options: .firesOnRecordCreation)
        
        let notification = CKSubscription.NotificationInfo()
        notification.title = "You have a new match!"
        notification.alertBody = "Click here to see what it is!"
        notification.soundName = "default"
        
        subscription.notificationInfo = notification
        
        CKContainer.default().publicCloudDatabase.save(subscription) {subscription, error in
            if let error = error {
                print(error.localizedDescription)
            } else {
                print("successfully subscribed to notification")
            }
            
        }
        
    }
    
}
