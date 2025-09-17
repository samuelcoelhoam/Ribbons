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
    
    func saveMedia(
        media: MediaType,
        to chat: Chat,
        retryCount: Int = 0,
        maxRetries: Int = 3,
        completion: @escaping (Result<CKRecord.ID, Error>) -> Void
    ) {
        guard retryCount < maxRetries else {
            completion(.failure(NSError(domain: "SaveMedia", code: -1, userInfo: [NSLocalizedDescriptionKey: "Número máximo de tentativas atingido"])))
            return
        }
        
        // 🔑 Cria arquivo temporário
        let fileName = "media_\(chat.id)_\(UUID().uuidString).\(media.fileExtension)"
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        
        do {
            switch media {
            case .photo(let image):
                guard let imageData = image.jpegData(compressionQuality: 0.8) else {
                    throw NSError(domain: "SaveMedia", code: -2, userInfo: [NSLocalizedDescriptionKey: "Erro ao converter imagem para JPEG"])
                }
                try imageData.write(to: tempURL)
                
            case .video(let url), .audio(let url):
                do {
                    let ext = url.pathExtension.isEmpty ? media.fileExtension : url.pathExtension
                    let fileName = "media_\(chat.id)_\(UUID().uuidString).\(ext)"
                    let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
                    
                    try FileManager.default.copyItem(at: url, to: tempURL)
                    
                    // daqui você salva no CloudKit ou usa o tempURL
                    print("Arquivo pronto em:", tempURL)
                    
                } catch {
                    print("Erro ao copiar mídia:", error)
                }
            }
        } catch {
            completion(.failure(error))
            return
        }
        
        // 🔑 Cria CKAsset
        let asset = CKAsset(fileURL: tempURL)
        let record = CKRecord(recordType: media.recordType)
        record["file"] = asset
        
        CloudKitService.shared.save(record: record) { saveResult in
            self.cleanupTempFile(tempURL)
            
            switch saveResult {
            case .success(let record):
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
    
    
    //    func savePhoto(
    //        image: UIImage,
    //        to chat: Chat,
    //        retryCount: Int = 0,
    //        maxRetries: Int = 3,
    //        completion: @escaping (Result<CKRecord.ID, Error>) -> Void
    //    ) {
    //        guard retryCount < maxRetries else {
    //            completion(.failure(NSError(domain: "SavePhoto", code: -1, userInfo: [NSLocalizedDescriptionKey: "Número máximo de tentativas atingido"])))
    //            return
    //        }
    //
    //        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
    //            completion(.failure(NSError(domain: "SavePhoto", code: -2, userInfo: [NSLocalizedDescriptionKey: "Erro ao converter imagem para JPEG"])))
    //            return
    //        }
    //
    //        let fileName = "photo_\(chat.id)_\(UUID().uuidString).jpg"
    //        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
    //
    //        do {
    //            try imageData.write(to: tempURL)
    //        } catch {
    //            completion(.failure(error))
    //            return
    //        }
    //
    //        let asset = CKAsset(fileURL: tempURL)
    //        let photoRecord = CKRecord(recordType: "Photo")
    //        photoRecord["image"] = asset
    //
    //        CloudKitService.shared.save(record: photoRecord) { saveResult in
    //            self.cleanupTempFile(tempURL)
    //
    //            switch saveResult {
    //            case .success(let record):
    //                completion(.success(record.recordID))
    //            case .failure(let error as CKError):
    //                self.handleCloudKitError(error) {
    //                    self.savePhoto(image: image, to: chat, retryCount: retryCount + 1, completion: completion)
    //                }
    //            case .failure(let error):
    //                completion(.failure(error))
    //            }
    //        }
    //    }
    //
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
    //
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
    //
    //    func sendPhotoMessage(image: UIImage, to chat: Chat) {
    //        guard let currentUserId = userRepository.currentUser?.recordID.recordName else { return }
    //
    //        savePhoto(image: image, to: chat) { result in
    //            switch result {
    //            case .success(let recordID):
    //                // Cria mensagem .photo com referência ao CKRecord
    //                let newMessage = Message(
    //                    id: UUID().uuidString,
    //                    senderId: currentUserId,
    //                    type: .photo,
    //                    text: "",
    //                    mediaURL: recordID.recordName, // 🔑 guarda o recordName do CloudKit
    //                    received: false,
    //                    readBy: [],
    //                    timestamp: Date(),
    //                    duration: nil
    //                )
    //
    //                do {
    //                    try self.db.collection("chats")
    //                        .document(chat.id)
    //                        .collection("messages")
    //                        .document(newMessage.id)
    //                        .setData(from: newMessage)
    //                } catch {
    //                    print("Erro ao enviar mensagem de foto: \(error)")
    //                }
    //
    //            case .failure(let error):
    //                print("Falha ao salvar foto no CloudKit: \(error)")
    //            }
    //        }
    //    }
    //
    //    func saveVideo(
    //        videoURL: URL,
    //        to chat: Chat,
    //        retryCount: Int = 0,
    //        maxRetries: Int = 3,
    //        completion: @escaping (Result<CKRecord.ID, Error>) -> Void
    //    ) {
    //        guard retryCount < maxRetries else {
    //            completion(.failure(NSError(domain: "SaveVideo", code: -1, userInfo: [NSLocalizedDescriptionKey: "Número máximo de tentativas atingido"])))
    //            return
    //        }
    //
    //        let fileName = "video_\(chat.id)_\(UUID().uuidString).mov"
    //        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
    //
    //        do {
    //            // Copia o arquivo original (pode estar na galeria) para temp
    //            try FileManager.default.copyItem(at: videoURL, to: tempURL)
    //        } catch {
    //            completion(.failure(error))
    //            return
    //        }
    //
    //        let asset = CKAsset(fileURL: tempURL)
    //        let videoRecord = CKRecord(recordType: "Video")
    //        videoRecord["file"] = asset
    //
    //        CloudKitService.shared.save(record: videoRecord) { saveResult in
    //            self.cleanupTempFile(tempURL)
    //
    //            switch saveResult {
    //            case .success(let record):
    //                completion(.success(record.recordID))
    //            case .failure(let error as CKError):
    //                self.handleCloudKitError(error) {
    //                    self.saveVideo(videoURL: videoURL, to: chat, retryCount: retryCount + 1, completion: completion)
    //                }
    //            case .failure(let error):
    //                completion(.failure(error))
    //            }
    //        }
    //    }
    //
    //    func sendVideoMessage(videoURL: URL, to chat: Chat, duration: TimeInterval? = nil) {
    //        guard let currentUserId = userRepository.currentUser?.recordID.recordName else { return }
    //
    //        saveVideo(videoURL: videoURL, to: chat) { result in
    //            switch result {
    //            case .success(let recordID):
    //                let newMessage = Message(
    //                    id: UUID().uuidString,
    //                    senderId: currentUserId,
    //                    type: .video,
    //                    text: "",
    //                    mediaURL: recordID.recordName,
    //                    received: false,
    //                    readBy: [],
    //                    timestamp: Date(),
    //                    duration: duration
    //                )
    //
    //                do {
    //                    try self.db.collection("chats")
    //                        .document(chat.id)
    //                        .collection("messages")
    //                        .document(newMessage.id)
    //                        .setData(from: newMessage)
    //                } catch {
    //                    print("Erro ao enviar mensagem de vídeo: \(error)")
    //                }
    //
    //            case .failure(let error):
    //                print("Falha ao salvar vídeo no CloudKit: \(error)")
    //            }
    //        }
    //    }
    //
    //    func saveAudio(
    //        audioURL: URL,
    //        to chat: Chat,
    //        retryCount: Int = 0,
    //        maxRetries: Int = 3,
    //        completion: @escaping (Result<CKRecord.ID, Error>) -> Void
    //    ) {
    //        guard retryCount < maxRetries else {
    //            completion(.failure(NSError(domain: "SaveAudio", code: -1, userInfo: [NSLocalizedDescriptionKey: "Número máximo de tentativas atingido"])))
    //            return
    //        }
    //
    //        let fileName = "audio_\(chat.id)_\(UUID().uuidString).m4a"
    //        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
    //
    //        do {
    //            try FileManager.default.copyItem(at: audioURL, to: tempURL)
    //        } catch {
    //            completion(.failure(error))
    //            return
    //        }
    //
    //        let asset = CKAsset(fileURL: tempURL)
    //        let audioRecord = CKRecord(recordType: "Audio")
    //        audioRecord["file"] = asset
    //
    //        CloudKitService.shared.save(record: audioRecord) { saveResult in
    //            self.cleanupTempFile(tempURL)
    //
    //            switch saveResult {
    //            case .success(let record):
    //                completion(.success(record.recordID))
    //            case .failure(let error as CKError):
    //                self.handleCloudKitError(error) {
    //                    self.saveAudio(audioURL: audioURL, to: chat, retryCount: retryCount + 1, completion: completion)
    //                }
    //            case .failure(let error):
    //                completion(.failure(error))
    //            }
    //        }
    //    }
    //
    //    func sendAudioMessage(audioURL: URL, to chat: Chat, duration: TimeInterval) {
    //        guard let currentUserId = userRepository.currentUser?.recordID.recordName else { return }
    //
    //        saveAudio(audioURL: audioURL, to: chat) { result in
    //            switch result {
    //            case .success(let recordID):
    //                let newMessage = Message(
    //                    id: UUID().uuidString,
    //                    senderId: currentUserId,
    //                    type: .audio,
    //                    text: "",
    //                    mediaURL: recordID.recordName,
    //                    received: false,
    //                    readBy: [],
    //                    timestamp: Date(),
    //                    duration: duration
    //                )
    //
    //                do {
    //                    try self.db.collection("chats")
    //                        .document(chat.id)
    //                        .collection("messages")
    //                        .document(newMessage.id)
    //                        .setData(from: newMessage)
    //                } catch {
    //                    print("Erro ao enviar mensagem de áudio: \(error)")
    //                }
    //
    //            case .failure(let error):
    //                print("Falha ao salvar áudio no CloudKit: \(error)")
    //            }
    //        }
    //    }
    
}

