//
//  MessageRow.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 11/09/25.
//

import SwiftUI
import CloudKit
import AVFoundation
import AVKit

struct MessageRow: View {
    //    let message: Message
    //    let currentUser: String
    //    @EnvironmentObject var replyViewModel: ReplyViewModel
    @EnvironmentObject var chatManager: ChatManager
    @State private var loadedImage: UIImage?
    @State private var videoURL: URL?
    @State private var audioURL: URL?
    @State private var audioPlayer: AVAudioPlayer?
    @State private var isPlaying = false
    @State private var offset: CGFloat = 0
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    
    let message: Message
    let currentUser: String
    @EnvironmentObject var replyViewModel: ReplyViewModel
    @ObservedObject var viewModel: MessageRowViewModel
    
    private var isCurrentUser: Bool { message.senderId == currentUser }
    
    var body: some View {
        VStack(alignment: isCurrentUser ? .trailing : .leading, spacing: 4) {
            // reply preview omitted for brevity...
            if let preview = repliedMessagePreview {
                if preview.type == .match {
                    if isCurrentUser { Spacer() }
                    if let match = exploreViewModel.matches.first(where: {
                        $0.id == UUID(uuidString: message.matchId ?? "")
                    }) {
                        MatchReplyPreviewView(
                            match: match,
                            isOwner: isCurrentUser,
                            onCancel: { replyViewModel.cancelReply() }
                        )
                        .padding(.bottom, isCurrentUser ? 10 : 0 )
                    }
                    
                    if !isCurrentUser { Spacer() }
                } else if preview.type == .interest {
                    if isCurrentUser { Spacer() }
                    if let media = exploreViewModel.allMedia.first(where: {
                        $0.id == message.repliedToMessageId
                    }) {
                        InterestReplyPreviewView(item: media,
                                                 isOwner: isCurrentUser,
                                                 onCancel: { replyViewModel.cancelReply()
                        }
                        )
                        .padding(.bottom)
                        
                    }
                    
                    if !isCurrentUser { Spacer() }
                } else {
                    HStack {
                        if isCurrentUser { Spacer() }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Respondendo a:")
                                .font(.caption2)
                                .foregroundColor(.gray)
                            
                            HStack(spacing: 4) {
                                Image(systemName: iconForMessageType(preview.type ?? .match))
                                    .font(.system(size: 10))
                                    .foregroundColor(.gray)
                                
                                Text(preview.text)
                                    .font(.system(size: 12))
                                    .foregroundColor(.gray)
                                    .lineLimit(1)
                            }
                        }
                        .padding(8)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(6)
                        
                        if !isCurrentUser { Spacer() }
                    }
                }
            }
            HStack {
                
                if isCurrentUser { Spacer() }
                content
                if !isCurrentUser { Spacer() }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 2)
    }
    
    // MARK: - Helper Functions
    
    private func iconForMessageType(_ type: MessageType) -> String {
        switch type {
        case .text: return "text.bubble"
        case .photo: return "photo"
        case .video: return "video"
        case .audio: return "mic"
        case .match: return "person.2.fill"
        case .interest: return "person.2.fill"
            
        }
    }
    
    @ViewBuilder
    private var content: some View {
        switch message.type {
        case .text:
            Text(message.text)
                .padding(10)
                .background(Rectangle()
                    .fill(isCurrentUser ? Color.primaryText : Color.friendMessage.opacity(0.7))
                    .cornerRadius(15, corners: isCurrentUser ? [.bottomLeft,.topLeft,.topRight] : [.bottomRight,.topLeft,.topRight])
                )
                .foregroundColor(isCurrentUser ? .ourWhite : .textMessage)
        case .photo:
            if let image = viewModel.image {
                Image(uiImage: image).resizable().scaledToFill().frame(width:150,height:150).clipped().cornerRadius(12)
            } else {
                ProgressView().onAppear { viewModel.loadMediaIfNeeded(for: message) }
            }
        case .video:
            if let url = viewModel.videoURL {
                VideoPlayer(player: AVPlayer(url: url)).frame(width:200,height:200).cornerRadius(12)
            } else {
                ProgressView().onAppear { viewModel.loadMediaIfNeeded(for: message) }
            }
        case .audio:
            if viewModel.audioURL != nil {
                Button(action: { viewModel.toggleAudioPlayback() }) {
                    HStack {
                        Image(systemName: viewModel.isPlaying ? "stop.circle.fill" : "play.circle.fill")
                        Text("Áudio")
                    }
                }
                .onAppear { viewModel.loadMediaIfNeeded(for: message) }
            } else {
                ProgressView().onAppear { viewModel.loadMediaIfNeeded(for: message) }
            }
        case .match:
            Text("Match")
            
        case .interest:
            Text("Interest")
        }
    }
    private var repliedMessage: Message? {
        guard let repliedToId = message.repliedToMessageId else { return nil }
        return chatManager.getMessage(by: repliedToId)
    }
    
    private var repliedMessagePreview: (text: String, type: MessageType?)? {
        // Se for resposta a uma Message existente
        if let repliedToId = message.repliedToMessageId,
           message.repliedToMessageFont == .message,
           let msg = chatManager.getMessage(by: repliedToId) {
            return (text: msg.text, type: msg.type)
        }
        
        // Se for resposta a um Match (não será uma Message no banco de mensagens)
        if let repliedToId = message.repliedToMessageId,
           let repliedUsers = message.matchUsers {
            
            if let match = exploreViewModel.matches.first(where: { match in
                let hasInterest = match.interests.contains { $0.id == repliedToId }
                let hasSameUsers = Set(match.users.map { $0.userId }) == Set(repliedUsers)
                return hasInterest && hasSameUsers
            }) {
                let preview = match.interests.first?.displayName ?? "Match"
                return (text: preview, type: .match)
            } else {
                return (text: message.repliedToMessageText ?? "Match", type: nil)
            }
        }
        
        if let repliedToId = message.repliedToMessageId,
           let owner = message.owner {
            
            if let item = exploreViewModel.allMedia.first(where: {
                $0.id == message.repliedToMessageId
            }) {
                let preview = item.displayName ?? "Match"
                print(item.displayName)
                return (text: preview, type: .interest)
            } else {
                return (text: message.repliedToMessageText ?? "Interest", type: nil)
            }
        }
        
        return nil
    }
}


// Helper para AVAudioPlayer delegate
class AudioPlayerDelegateWrapper: NSObject, AVAudioPlayerDelegate {
    let onFinish: () -> Void
    init(onFinish: @escaping () -> Void) { self.onFinish = onFinish }
    
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        onFinish()
    }
}

private class AVPlayerDelegateWrapper: NSObject, AVAudioPlayerDelegate {
    let onFinish: () -> Void
    init(onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
    }
    
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        onFinish()
    }
}
