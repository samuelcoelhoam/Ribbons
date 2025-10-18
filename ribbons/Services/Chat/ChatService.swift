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
import SwiftUI

@MainActor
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
    func loadChats() async {
        guard let currentUserId = userRepository.currentUser?.recordID.recordName else { return }
        
        // remove antigos listeners (para evitar duplicação)
        listeners.forEach { $0.remove() }
        listeners.removeAll()
        
        do {
            let querySnapshot = try await db.collection("chats")
                .whereField("userIds", arrayContains: currentUserId)
                .getDocuments()
            
            guard !querySnapshot.documents.isEmpty else { return }
            
            self.chats = querySnapshot.documents.compactMap { doc in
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
        } catch {
            print("Error fetching chats: \(error)")
        }
    }
    
    //MARK: - Listen to messages for one chat
//    private func listenMessages(for chat: inout Chat) {
//        let chatId = chat.id
//        let listener = db.collection("chats")
//            .document(chatId)
//            .collection("messages")
//            .order(by: "timestamp")
//            .addSnapshotListener { querySnapshot, error in
//                if let error = error {
//                    print("Error fetching messages for chat \(chatId): \(error)")
//                    return
//                }
//                
//                guard let documents = querySnapshot?.documents else { return }
//                
//                let messages = documents.compactMap { doc -> Message? in
//                    do {
//                        var msg = try doc.data(as: Message.self)
//                        msg.id = doc.documentID
//                        return msg
//                    } catch {
//                        print("Error decoding Message: \(error)")
//                        return nil
//                    }
//                }
//                
//                if let index = self.chats.firstIndex(where: { $0.id == chatId }) {
//                    self.chats[index].messages = messages
//                }
//            }
//        
//        listeners.append(listener)
//    }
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
                    
                    // Atualize na main thread para garantir que as views sejam atualizadas
                    DispatchQueue.main.async {
                        if let index = self.chats.firstIndex(where: { $0.id == chatId }) {
                            self.chats[index].messages = messages
                            // Forçar uma atualização do objeto publicador
                            self.objectWillChange.send()
                        }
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
    func saveMedia(
        media: MediaType,
        to chat: Chat,
        retryCount: Int = 0,
        maxRetries: Int = 3,
        completion: @escaping (Result<CKRecord.ID, Error>) -> Void
    ) {
        guard retryCount < maxRetries else {
            completion(.failure(NSError(domain: "SaveMedia", code: -1, userInfo: [
                NSLocalizedDescriptionKey: "Número máximo de tentativas atingido"
            ])))
            return
        }

        // Cria um tempURL inicial genérico
        var tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(
            "media_\(chat.id)_\(UUID().uuidString).\(media.fileExtension)"
        )

        do {
            switch media {
            case .photo(let image):
                guard let imageData = image.jpegData(compressionQuality: 0.8) else {
                    throw NSError(domain: "SaveMedia", code: -2, userInfo: [
                        NSLocalizedDescriptionKey: "Erro ao converter imagem para JPEG"
                    ])
                }
                try imageData.write(to: tempURL)

            case .video(let url), .audio(let url):
                let ext = url.pathExtension.isEmpty ? media.fileExtension : url.pathExtension
                tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(
                    "media_\(chat.id)_\(UUID().uuidString).\(ext)"
                )
                try FileManager.default.copyItem(at: url, to: tempURL)
            }
        } catch {
            completion(.failure(error))
            return
        }

        let asset = CKAsset(fileURL: tempURL)
        let record = CKRecord(recordType: media.recordType)
        record["file"] = asset

        CloudKitService.shared.save(record: record) { saveResult in
            self.cleanupTempFile(tempURL)

            switch saveResult {
            case .success(let record):
                if let data = try? Data(contentsOf: tempURL) {
                    _ = MediaCacheManager.shared.save(data: data, recordName: record.recordID.recordName, ext: media.fileExtension)
                }
                completion(.success(record.recordID))
            case .failure(let error as CKError):
                self.handleCloudKitError(error) {
                    self.saveMedia(media: media, to: chat, retryCount: retryCount + 1, completion: completion)
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }    
    
    func sendMediaMessage(media: MediaType, to chat: Chat, duration: TimeInterval? = nil) {
        guard let currentUserId = userRepository.currentUser?.recordID.recordName else { return }
        
        saveMedia(media: media, to: chat) { result in
            switch result {
            case .success(let recordID):
                let messageType: MessageType
                switch media {
                case .photo: messageType = .photo
                case .video: messageType = .video
                case .audio: messageType = .audio
                }
                
                let newMessage = Message(
                    id: UUID().uuidString,
                    senderId: currentUserId,
                    type: messageType,
                    text: "",
                    mediaURL: recordID.recordName,
                    received: false,
                    readBy: [],
                    timestamp: Date(),
                    duration: duration
                )
                
                do {
                    try self.db.collection("chats")
                        .document(chat.id)
                        .collection("messages")
                        .document(newMessage.id)
                        .setData(from: newMessage)
                } catch {
                    print("Erro ao enviar mensagem de mídia: \(error)")
                }
                
            case .failure(let error):
                print("Falha ao salvar mídia no CloudKit: \(error)")
            }
        }
    }
    
    func handleCloudKitError(_ error: CKError, retryBlock: @escaping () -> Void) {
        if let retryAfter = error.userInfo[CKErrorRetryAfterKey] as? TimeInterval {
            print("Tentando novamente após \(retryAfter) segundos")
            DispatchQueue.global().asyncAfter(deadline: .now() + retryAfter) {
                retryBlock()
            }
        } else {
            // Se não houver tempo específico, usar um tempo padrão
            print("Erro sem tempo de retry específico, tentando em 5 segundos")
            DispatchQueue.global().asyncAfter(deadline: .now() + 5) {
                retryBlock()
            }
        }
    }
    
    // Função para limpar arquivos temporários
    func cleanupTempFile(_ url: URL) {
        do {
            if FileManager.default.fileExists(atPath: url.path) {
                try FileManager.default.removeItem(at: url)
                print("Arquivo temporário removido: \(url.lastPathComponent)")
            }
        } catch {
            print("Erro ao remover arquivo temporário: \(error)")
        }
    }
    
}

// Adicione esta extensão para animações suaves
extension AnyTransition {
    static var slideAndFade: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .bottom).combined(with: .opacity),
            removal: .move(edge: .bottom).combined(with: .opacity)
        )
    }
}


extension ChatService {
    func sendReplyMessage(text: String, to chat: Chat, repliedToMessage: Message) {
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
            duration: nil,
            repliedToMessageId: repliedToMessage.id,
            repliedToMessageText: repliedToMessage.text,
            repliedToMessageType: repliedToMessage.type,
            repliedToMessageFont: .message
        )
        
        do {
            try db.collection("chats")
                .document(chat.id)
                .collection("messages")
                .document(newMessage.id)
                .setData(from: newMessage)
        } catch {
            print("Error sending reply message: \(error)")
        }
    }
    
    func sendReplyMatch(text: String, to chat: Chat, repliedToMatch: Match) {
        guard let currentUserId = userRepository.currentUser?.recordID.recordName else { return }
        print("entrou aqui")
        let newMessage = Message(
            id: UUID().uuidString,
            senderId: currentUserId,
            type: .text,
            text: text,
            mediaURL: nil,
            received: false,
            readBy: [],
            timestamp: Date(),
            duration: nil,
            matchUsers: [repliedToMatch.users[0].recordID.recordName,repliedToMatch.users[1].recordID.recordName],
            repliedToMessageId: repliedToMatch.interests.first?.recordID.recordName,
            repliedToMessageFont: .match,
            matchId: repliedToMatch.id.uuidString
        )

        do {
            try db.collection("chats")
                .document(chat.id)
                .collection("messages")
                .document(newMessage.id)
                .setData(from: newMessage)
            print("respondendo ao match de \(repliedToMatch.interests.first?.displayName)")
        } catch {
            print("Error sending reply message: \(error)")
        }
    }
    
    func sendReplyInterest(text: String, to chat: Chat, repliedToInterest: MediaItem) {
        guard let currentUserId = userRepository.currentUser?.recordID.recordName else { return }
        print("entrou aqui")
        let newMessage = Message(
            id: UUID().uuidString,
            senderId: currentUserId,
            type: .text,
            text: text,
            mediaURL: nil,
            received: false,
            readBy: [],
            timestamp: Date(),
            duration: nil,
            owner: repliedToInterest.owner?.recordID.recordName,
            repliedToMessageId: repliedToInterest.id,
            repliedToMessageFont: .match
        )

        do {
            try db.collection("chats")
                .document(chat.id)
                .collection("messages")
                .document(newMessage.id)
                .setData(from: newMessage)
        } catch {
            print("Error sending reply message: \(error)")
        }
    }

    
    func sendMediaReplyMessage(media: MediaType, to chat: Chat, repliedToMessage: Message, duration: TimeInterval? = nil) {
        guard let currentUserId = userRepository.currentUser?.recordID.recordName else { return }
        
        saveMedia(media: media, to: chat) { result in
            switch result {
            case .success(let recordID):
                let messageType: MessageType
                switch media {
                case .photo: messageType = .photo
                case .video: messageType = .video
                case .audio: messageType = .audio
                }
                
                let newMessage = Message(
                    id: UUID().uuidString,
                    senderId: currentUserId,
                    type: messageType,
                    text: "",
                    mediaURL: recordID.recordName,
                    received: false,
                    readBy: [],
                    timestamp: Date(),
                    duration: duration,
                    repliedToMessageId: repliedToMessage.id,
                    repliedToMessageText: repliedToMessage.text,
                    repliedToMessageType: repliedToMessage.type,
                    repliedToMessageFont: .message
                )
                
                do {
                    try self.db.collection("chats")
                        .document(chat.id)
                        .collection("messages")
                        .document(newMessage.id)
                        .setData(from: newMessage)
                } catch {
                    print("Erro ao enviar mensagem de mídia como resposta: \(error)")
                }
                
            case .failure(let error):
                print("Falha ao salvar mídia no CloudKit: \(error)")
            }
        }
    }
}

extension ChatService {
    
    // MARK: - Read Status Management
    
    /// Marcar mensagem como lida pelo usuário atual
    func markMessageAsRead(_ message: Message, in chat: Chat) {
        guard let currentUserId = userRepository.currentUser?.recordID.recordName else { return }
        
        // Se o usuário já marcou como lida, não fazer nada
        if message.readBy.contains(currentUserId) || message.senderId == currentUserId {
            return
        }
        
        var updatedReadBy = message.readBy
        updatedReadBy.append(currentUserId)
        
        updateMessageReadStatus(
            messageId: message.id,
            chatId: chat.id,
            readBy: updatedReadBy
        )
    }
    
    /// Marcar todas as mensagens não lidas do chat como lidas
    func markAllMessagesAsRead(in chat: Chat) {
        guard let currentUserId = userRepository.currentUser?.recordID.recordName else { return }
        
        let unreadMessages = chat.messages.filter { message in
            message.senderId != currentUserId && !message.readBy.contains(currentUserId)
        }
        
        for message in unreadMessages {
            var updatedReadBy = message.readBy
            updatedReadBy.append(currentUserId)
            
            updateMessageReadStatus(
                messageId: message.id,
                chatId: chat.id,
                readBy: updatedReadBy
            )
        }
    }
    
    /// Atualizar o status de leitura no Firestore
    private func updateMessageReadStatus(messageId: String, chatId: String, readBy: [String]) {
        db.collection("chats")
            .document(chatId)
            .collection("messages")
            .document(messageId)
            .updateData([
                "readBy": readBy
            ]) { error in
                if let error = error {
                    print("Erro ao atualizar status de leitura: \(error)")
                } else {
                    print("Status de leitura atualizado para mensagem \(messageId)")
                }
            }
    }
    
    // MARK: - Last Message Functions
    
    /// Obter a última mensagem de um chat específico
    func getLastMessage(for chat: Chat) -> Message? {
        return chat.messages
            .sorted(by: { $0.timestamp > $1.timestamp })
            .first
    }
    
    /// Obter a última mensagem de todos os chats (útil para lista de conversas)
    func getLastMessagesForAllChats() -> [String: Message] {
        var lastMessages: [String: Message] = [:]
        
        for chat in chats {
            if let lastMessage = getLastMessage(for: chat) {
                lastMessages[chat.id] = lastMessage
            }
        }
        
        return lastMessages
    }
    
    /// Obter o número de mensagens não lidas em um chat
    func getUnreadMessageCount(for chat: Chat) -> Int {
        guard let currentUserId = userRepository.currentUser?.recordID.recordName else { return 0 }
        
        return chat.messages.filter { message in
            message.senderId != currentUserId && !message.readBy.contains(currentUserId)
        }.count
    }
    
    /// Obter a última mensagem não lida de um chat
    func getLastUnreadMessage(for chat: Chat) -> Message? {
        guard let currentUserId = userRepository.currentUser?.recordID.recordName else { return nil }
        
        return chat.messages
            .filter { message in
                message.senderId != currentUserId && !message.readBy.contains(currentUserId)
            }
            .sorted(by: { $0.timestamp > $1.timestamp })
            .first
    }
}

extension ChatService: ChatRepository {
    var chatsPublisher: Published<[Chat]>.Publisher { $chats }
}
