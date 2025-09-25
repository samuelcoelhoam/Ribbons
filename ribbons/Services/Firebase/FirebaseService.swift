//
//  FirebaseService.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 24/09/25.
//


import Foundation
import FirebaseFirestore
import os

final class FirebaseService {
    private let db = Firestore.firestore()
    private let log = Logger()
    
    // MARK: - Deletar um chat específico
    func deleteChat(_ chat: Chat, completion: ((Bool) -> Void)? = nil) {
        db.collection("chats").document(chat.id).delete { [weak self] error in
            if let error = error {
                self?.log.error("error: deleteChat() -> \(error.localizedDescription)")
                completion?(false)
            } else {
                self?.log.info("info: deleteChat() -> Chat deletado com id \(chat.id)")
                completion?(true)
            }
        }
    }
    
    // MARK: - Deletar todos os chats de um usuário
    func deleteAllChats(forUserId userId: String, completion: ((Bool) -> Void)? = nil) {
        db.collection("chats")
            .whereField("userIds", arrayContains: userId)
            .getDocuments { [weak self] snapshot, error in
                if let error = error {
                    self?.log.error("error: deleteAllChats(forUserId:) -> \(error.localizedDescription)")
                    completion?(false)
                    return
                }
                
                guard let documents = snapshot?.documents, !documents.isEmpty else {
                    self?.log.info("info: deleteAllChats(forUserId:) -> Nenhum chat encontrado para o usuário \(userId)")
                    completion?(true)
                    return
                }
                
                let batch = self?.db.batch()
                documents.forEach { doc in
                    batch?.deleteDocument(doc.reference)
                }
                
                batch?.commit { batchError in
                    if let batchError = batchError {
                        self?.log.error("error: deleteAllChats(forUserId:) -> \(batchError.localizedDescription)")
                        completion?(false)
                    } else {
                        self?.log.info("info: deleteAllChats(forUserId:) -> Todos os chats do usuário \(userId) foram deletados")
                        completion?(true)
                    }
                }
            }
    }
    
    
    func deleteAllChatsWithFriend(forUserId userId: String, forFriendID friendID: String,completion: ((Bool) -> Void)? = nil) {
        db.collection("chats")

            .whereField("userIds", in: [[userId, friendID], [friendID, userId]])
            .getDocuments { [weak self] snapshot, error in
                if let error = error {
                    self?.log.error("error: deleteAllChatsWithFriend(forUserId:) -> \(error.localizedDescription)")
                    completion?(false)
                    return
                }
                
                guard let documents = snapshot?.documents, !documents.isEmpty else {
                    self?.log.info("info: deleteAllChatsWithFriend(forUserId:) -> Nenhum chat encontrado para o usuário \(userId)")
                    completion?(true)
                    return
                }
                
                let batch = self?.db.batch()
                documents.forEach { doc in
                    batch?.deleteDocument(doc.reference)
                }
                
                batch?.commit { batchError in
                    if let batchError = batchError {
                        self?.log.error("error: deleteAllChatsWithFriend(forUserId:) -> \(batchError.localizedDescription)")
                        completion?(false)
                    } else {
                        self?.log.info("info: deleteAllChatsWithFriend(forUserId:) -> Todos os chats do usuário \(userId) foram deletados")
                        completion?(true)
                    }
                }
            }
    }
}
