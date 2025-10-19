//
//  ReplyViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 19/09/25.
//

import Foundation


class ReplyViewModel: ObservableObject {
    @Published var replyingToMessage: Message?
    @Published var replyingToMatch: Match?
    @Published var replyingToInterest: MediaItem?

    @Published var isReplying: Bool = false
    
    func startReplying(to message: Message) {

        replyingToMessage = message
        isReplying = true
    }
    func startReplyingMatch(to match: Match) {
        replyingToMessage = nil
        replyingToInterest = nil
        replyingToMatch = match
        isReplying = true
    }
    
    func startReplyingInterest(to item: MediaItem) {
        replyingToMessage = nil
        replyingToMatch = nil
        replyingToInterest = item
        isReplying = true
    }
    
    func cancelReply() {
        replyingToMessage = nil
        replyingToMatch = nil
        isReplying = false
    }
    
    func sendReply() {
        replyingToMessage = nil
        replyingToMatch = nil
        isReplying = false
    }
    
    // Helper to get reply preview text
    func getReplyPreviewText() -> String {
        guard let message = replyingToMessage else { return "" }
        
        switch message.type {
        case .text:
            return message.text.prefix(30) + (message.text.count > 30 ? "..." : "")
        case .photo:
            return "📷 Foto"
        case .video:
            return "🎥 Vídeo"
        case .audio:
            return "🎵 Áudio"
        case .match:
            return "🎵 Match"
        case .interest:
            return "🎵 Interest"
        }
    }
}
