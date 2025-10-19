//
//  ChatViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/09/25.
//

import Foundation
import AVFoundation

@MainActor
final class ChatViewModel: ObservableObject {
    @Published private(set) var chat: Chat
    @Published var messages: [Message] = []
    @Published var isLoading: Bool = false
    
    private let repository: ChatRepository
    private var userRepo: UserRepository = .shared
    
    init(chat: Chat, repository: ChatRepository? = nil) {
        if let repository {
            self.repository = repository
            self.chat = chat
            self.messages = chat.messages
        } else {
            self.repository = ChatService.shared
            self.chat = chat
            self.messages = chat.messages
        }
    }
    
    func refreshFromServiceIfNeeded() {
        // Keep messages in sync with service
        if let svc = repository as? ChatService,
           let remoteChat = svc.chats.first(where: { $0.id == chat.id }) {
            self.chat = remoteChat
            self.messages = remoteChat.messages
        }
    }
    
    func sendText(_ text: String) {
        repository.sendTextMessage(text: text, to: chat)
    }
    
    func sendMedia(_ media: MediaType, duration: TimeInterval? = nil) {
        repository.sendMediaMessage(media: media, to: chat, duration: duration)
    }
    
    func sendReply(text: String, repliedTo message: Message) {
        repository.sendReplyMessage(text: text, to: chat, repliedToMessage: message)
    }
    
    func sendReplyMatch(text: String, match: Match) {
        repository.sendReplyMatch(text: text, to: chat, repliedToMatch: match)
    }
    
    func sendReplyInterest(text: String, media: MediaItem) {
        repository.sendReplyInterest(text: text, to: chat, repliedToInterest: media)
    }
    
    func markAsRead(_ message: Message) {
        repository.markMessageAsRead(message, in: chat)
    }
    
    func markAllAsRead() {
        repository.markAllMessagesAsRead(in: chat)
    }
    
    // call periodically (e.g. onAppear or when ChatService updates)
    func bindUpdates() {
        refreshFromServiceIfNeeded()
    }
}

//class ChatViewModel: ObservableObject {
//    
//    func requestCameraPermission(completion: @escaping (Bool) -> Void) {
//        let status = AVCaptureDevice.authorizationStatus(for: .video)
//        switch status {
//        case .authorized:
//            completion(true)
//        case .notDetermined:
//            AVCaptureDevice.requestAccess(for: .video) { granted in
//                DispatchQueue.main.async {
//                    completion(granted)
//                }
//            }
//        case .denied, .restricted:
//            completion(false)
//        @unknown default:
//            completion(false)
//        }
//    }
//    
//    
//}
