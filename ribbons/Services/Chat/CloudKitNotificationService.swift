//
//  CloudKitNotificationService.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 22/10/25.
//


import Foundation
import CloudKit

class CloudKitNotificationService {
    static let shared = CloudKitNotificationService()
    private let container = CKContainer.default()
    private let database: CKDatabase

    private init() {
        self.database = container.publicCloudDatabase
    }

    func subscribeToChatMessages(chatId: String) {
        let predicate = NSPredicate(format: "chatId == %@", chatId)
        let subscription = CKQuerySubscription(
            recordType: "Message",
            predicate: predicate,
            options: .firesOnRecordCreation
        )

        let notificationInfo = CKSubscription.NotificationInfo()
        notificationInfo.alertBody = "Você recebeu uma nova mensagem"
        notificationInfo.shouldBadge = true
        notificationInfo.soundName = "default"
        subscription.notificationInfo = notificationInfo

        database.save(subscription) { subscription, error in
            if let error = error {
                print("Erro ao criar subscription: \(error)")
            } else {
                print("Subscription criada com sucesso")
            }
        }
    }
}
