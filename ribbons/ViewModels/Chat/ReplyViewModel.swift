//
//  ReplyViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 19/09/25.
//


class ReplyViewModel: ObservableObject {
    @Published var replyingToMessage: Message?
    @Published var isReplying: Bool = false
    
    func startReplying(to message: Message) {
        replyingToMessage = message
        isReplying = true
    }
    
    func cancelReply() {
        replyingToMessage = nil
        isReplying = false
    }
    
    func sendReply() {
        replyingToMessage = nil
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
        }
    }
}
