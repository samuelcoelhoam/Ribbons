//
//  UserStatusService.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 22/10/25.
//


import FirebaseFirestore

class UserStatusService: ObservableObject {
    private let db = Firestore.firestore()

    func setActiveChat(_ chatId: String?, for userId: String) {
        let ref = db.collection("userStatus").document(userId)
        var data: [String: Any] = [
            "isOnline": true,
            "lastActive": Timestamp(date: Date())
        ]
        if let chatId = chatId {
            data["activeChatId"] = chatId
        }
        ref.setData(data, merge: true)
    }

    func clearActiveChat(for userId: String) {
        let ref = db.collection("userStatus").document(userId)
        ref.updateData([
            "activeChatId": FieldValue.delete()
        ])
    }
}
