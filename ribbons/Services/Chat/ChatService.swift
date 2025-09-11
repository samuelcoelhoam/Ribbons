//
//  FriendRequestService.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 10/09/25.
//

import Foundation
import Firebase
import FirebaseFirestore

class ChatService: ObservableObject{
    
    @Published var userRepository = UserRepository.shared
    @Published var chats: [Chat] = []
    static let shared = ChatService()
    private let db = Firestore.firestore()
    private var listeners: [ListenerRegistration] = []
    
    //MARK: CHAT RELATED BASIC OPERATIONS

    func createChat(with friendId: String) {
        guard let currentUserId = userRepository.currentUser?.recordID.recordName else { return }
        
        let newChat = Chat(
            id: "\(UUID())",
            userIds: [currentUserId, friendId],
            messages: []
        )
        
        do {
            let ref = try db.collection("chats").addDocument(from: newChat)
            print("Chat created with id \(ref.documentID)")
        } catch {
            print("Error creating chat: \(error)")
        }
    }
    
    //MARK: - Load all chats for the current user
    func loadChats() {
        guard let currentUserId = userRepository.currentUser?.recordID.recordName else { return }
        
        // remove antigos listeners (para evitar duplicação)
        listeners.forEach { $0.remove() }
        listeners.removeAll()
        
        db.collection("chats")
            .whereField("userIds", arrayContains: currentUserId)
            .addSnapshotListener { querySnapshot, error in
                if let error = error {
                    print("Error fetching chats: \(error)")
                    return
                }
                
                guard let documents = querySnapshot?.documents else { return }
                
                self.chats = documents.compactMap { doc in
                    do {
                        var chat = try doc.data(as: Chat.self)
                        chat.id = doc.documentID
                        
                        // escuta as mensagens desse chat
                        self.listenMessages(for: &chat)
                        return chat
                    } catch {
                        return nil
                    }
                }
            }
    }
    
    //MARK: - Listen to messages for one chat
    private func listenMessages(for chat: inout Chat) {
        let chatId = chat.id
        let listener = db.collection("chats")
            .document(chatId)
            .collection("messages")
            .order(by: "timestamp")
            .addSnapshotListener { querySnapshot, error in
                if let error = error {
                    print("Error fetching messages for chat \(chatId): \(error)")
                    return
                }
                
                guard let documents = querySnapshot?.documents else { return }
                
                let messages = documents.compactMap { doc -> Message? in
                    do {
                        var msg = try doc.data(as: Message.self)
                        msg.id = doc.documentID
                        return msg
                    } catch {
                        print("Error decoding Message: \(error)")
                        return nil
                    }
                }
                
                if let index = self.chats.firstIndex(where: { $0.id == chatId }) {
                    self.chats[index].messages = messages
                }
            }
        
        listeners.append(listener)
    }
//    func sendMessage(text: String) {
//        do {
//            // Create a new Message instance, with a unique ID, the text we passed, a received value set to false (since the user will always be the sender), and a timestamp
//            let newMessage = Message(id: "\(UUID())", text: text, received: false, timestamp: Date())
//            
//            // Create a new document in Firestore with the newMessage variable above, and use setData(from:) to convert the Message into Firestore data
//            // Note that setData(from:) is a function available only in FirebaseFirestoreSwift package - remember to import it at the top
//            try db.collection("messages").document().setData(from: newMessage)
//            
//        } catch {
//            // If we run into an error, print the error in the console
//            print("Error adding message to Firestore: \(error)")
//        }
//    }
}
    
