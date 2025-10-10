//
//  ReplyPreviewView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 19/09/25.
//

import SwiftUI

struct ReplyPreviewView: View {
    let message: Message
    let onCancel: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Respondendo a:")
                    .font(.caption2)
                    .foregroundColor(.gray)
                
                HStack(spacing: 8) {
                    // Icon indicating the type of message being replied to
                    Image(systemName: iconForMessageType(message.type))
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    Text(previewTextForMessage(message))
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                        .lineLimit(1)
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(8)
            
            Spacer()
            
            Button(action: onCancel) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.gray)
                    .font(.system(size: 20))
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 4)
        .background(Color.clear)
        .transition(.move(edge: .bottom))
    }
    
    private func iconForMessageType(_ type: MessageType) -> String {
        switch type {
        case .text: return "text.bubble"
        case .photo: return "photo"
        case .video: return "video"
        case .audio: return "mic"
        case .match:
            return "match"
        case .interest:
            return "interest"
        }
    }
    
    private func previewTextForMessage(_ message: Message) -> String {
        switch message.type {
        case .text:
            return message.text.prefix(30) + (message.text.count > 30 ? "..." : "")
        case .photo:
            return "Foto"
        case .video:
            return "Vídeo"
        case .audio:
            return "Áudio"
        case .match:
            return "Match"
        case .interest:
            return "Interest"
        }
    }
}
