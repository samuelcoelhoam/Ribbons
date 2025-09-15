//
//  FriendRequestService.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 10/09/25.
//

import Foundation
import Firebase
import FirebaseFirestore
import CloudKit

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
    func sendTextMessage(text: String, to chat: Chat) {
        guard let currentUserId = userRepository.currentUser?.recordID.recordName else { return }
        
        let newMessage = Message(
            id: UUID().uuidString,
            senderId: currentUserId,
            type: .text,
            text: text,
            mediaURL: nil,
            received: false,
            readBy: [],
            timestamp: Date(),
            duration: nil
        )
        
        do {
            try db.collection("chats")
                .document(chat.id)
                .collection("messages")
                .document(newMessage.id)
                .setData(from: newMessage)
        } catch {
            print("Error sending message: \(error)")
        }
    }
    
    func sendPhotoMessage(image: UIImage, to chat: Chat) {
        guard let currentUserId = userRepository.currentUser?.recordID.recordName else { return }
        guard let imageData = image.jpegData(compressionQuality: 0.8) else { return }
        
        // Criar arquivo temporário efêmero
        let tempURL = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("jpg")
        
        do {
            try (imageData as NSData).write(to: tempURL, options: .atomic)
        } catch {
            print("Erro ao salvar imagem temporária: \(error)")
            return
        }
        
        let userIds = chat.userIds
        guard userIds.count == 2 else { return }
        
        let predicate = NSPredicate(
            format: "userIds CONTAINS %@ AND userIds CONTAINS %@",
            userIds[0],
            userIds[1]
        )
        
        CloudKitService.shared.fetch(recordType: "Chat", predicate: predicate) { result in
            switch result {
            case .success(let records):
                guard let chatRecord = records.first else { return }
                
                CloudKitService.shared.update(
                    recordID: chatRecord.recordID,
                    modify: { record in
                        let asset = CKAsset(fileURL: tempURL)
                        var currentPhotos = record["photos"] as? [CKAsset] ?? []
                        currentPhotos.append(asset)
                        record["photos"] = currentPhotos as CKRecordValue
                    },
                    completion: { result in
                        switch result {
                        case .success:
                            // O sistema pode limpar tempURL depois, você não precisa
                            let newMessage = Message(
                                id: UUID().uuidString,
                                senderId: currentUserId,
                                type: .media,
                                text: "",
                                mediaURL: nil,
                                received: false,
                                readBy: [],
                                timestamp: Date(),
                                duration: nil
                            )
                            
                            do {
                                try self.db.collection("chats")
                                    .document(chat.id)
                                    .collection("messages")
                                    .document(newMessage.id)
                                    .setData(from: newMessage)
                            } catch {
                                print("Error sending photo message: \(error)")
                            }
                        case .failure(let error):
                            print("CloudKit save error: \(error)")
                        }
                    }
                )
            case .failure(let error):
                print("Erro ao buscar Chat no CloudKit: \(error)")
            }
        }
    }
}

