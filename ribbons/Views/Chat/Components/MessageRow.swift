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
            HStack {
                if isCurrentUser { Spacer() }
                content
                if !isCurrentUser { Spacer() }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 2)
    }
    
    private var messageContent: some View {
        Group {
            switch message.type {
            case .text:
                Text(message.text)
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 15)
                            .fill(isCurrentUser ? Color.primaryText : Color.white)
                    )
                    .foregroundColor(isCurrentUser ? .white : .secondaryText)
                
            case .photo:
                if let image = loadedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 150, height: 150)
                        .clipped()
                        .cornerRadius(12)
                } else {
                    ProgressView()
                        .frame(width: 150, height: 150)
                        .onAppear {
                            if mediaCache[message.id] == nil {
                                fetchPhoto()
                            } else if let cachedImage = mediaCache[message.id] as? UIImage {
                                loadedImage = cachedImage
                            }
                        }
                }
                
            case .video:
                if let url = videoURL {
                    VideoPlayer(player: AVPlayer(url: url))
                        .frame(width: 200, height: 200)
                        .cornerRadius(12)
                } else {
                    ProgressView()
                        .frame(width: 200, height: 200)
                        .onAppear {
                            if mediaCache[message.id] == nil {
                                fetchVideo()
                            } else if let cachedURL = mediaCache[message.id] as? URL {
                                videoURL = cachedURL
                            }
                        }
                }
                
            case .audio:
                if let audioURL = audioURL {
                    AudioPlayerView(
                        audioURL: audioURL,
                        isPlaying: $isPlaying,
                        audioPlayer: $audioPlayer
                    )
                } else {
                    ProgressView()
                        .onAppear {
                            if mediaCache[message.id] == nil {
                                fetchAudio()
                            } else if let cachedURL = mediaCache[message.id] as? URL {
                                audioURL = cachedURL
                            }
                        }
                }
            case .match:
                Text("ii")
            }
        }
    }
    
    // MARK: - Helper Functions
    
    private func iconForMessageType(_ type: MessageType) -> String {
        switch type {
        case .text: return "text.bubble"
        case .photo: return "photo"
        case .video: return "video"
        case .audio: return "mic"
        case .match: return "person.2.fill"
        }
    }
    
    @ViewBuilder
    private var content: some View {
        switch message.type {
        case .text:
            Text(message.text)
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 15).fill(isCurrentUser ? Color.primaryText : Color.grayLight))
                .foregroundColor(isCurrentUser ? .white : .secondaryText)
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
        }
    }
    // Cache for media to avoid re-fetching
    //    @State private var mediaCache = [String: Any]()
    //
    //    private var isCurrentUser: Bool {
    //        message.senderId == currentUser
    //    }
    //
    //    private var repliedMessage: Message? {
    //        guard let repliedToId = message.repliedToMessageId else { return nil }
    //        return chatManager.getMessage(by: repliedToId)
    //    }
    //
    //    private var repliedMessagePreview: (text: String, type: MessageType?)? {
    //        // Se for resposta a uma Message existente
    //        if let repliedToId = message.repliedToMessageId,
    //           message.repliedToMessageFont == .message,
    //           let msg = chatManager.getMessage(by: repliedToId) {
    //            return (text: msg.text, type: msg.type)
    //        }
    //
    //        // Se for resposta a um Match (não será uma Message no banco de mensagens)
    //        if let repliedToId = message.repliedToMessageId,
    //           let repliedUsers = message.matchUsers {
    //
    //            if let match = exploreViewModel.matches.first(where: { match in
    //                let hasInterest = match.interests.contains { $0.id == repliedToId }
    //                let hasSameUsers = Set(match.users.map { $0.userId }) == Set(repliedUsers)
    //                return hasInterest && hasSameUsers
    //            }) {
    //                let preview = match.interests.first?.displayName ?? "Match"
    //                return (text: preview, type: .match)
    //            } else {
    //                return (text: message.repliedToMessageText ?? "Match", type: nil)
    //            }
    //        }
    //
    //        return nil
    //    }
    //
    //
    //    var body: some View {
    //        VStack(alignment: isCurrentUser ? .trailing : .leading, spacing: 4) {
    //            // Show replied message or match preview
    //            if let preview = repliedMessagePreview {
    //                if preview.type == .match {
    //
    //                }
    //                HStack {
    //                    if isCurrentUser { Spacer() }
    //
    //                    VStack(alignment: .leading, spacing: 2) {
    //                        Text("Respondendo a:")
    //                            .font(.caption2)
    //                            .foregroundColor(.gray)
    //
    //                        HStack(spacing: 4) {
    //                            Image(systemName: iconForMessageType(preview.type ?? .match))
    //                                .font(.system(size: 10))
    //                                .foregroundColor(.gray)
    //
    //                            Text(preview.text)
    //                                .font(.system(size: 12))
    //                                .foregroundColor(.gray)
    //                                .lineLimit(1)
    //                        }
    //                    }
    //                    .padding(8)
    //                    .background(Color.gray.opacity(0.1))
    //                    .cornerRadius(6)
    //
    //                    if !isCurrentUser { Spacer() }
    //                }
    //            }
    //
    //            HStack {
    //                if isCurrentUser { Spacer() }
    //
    //                messageContent
    //                    .offset(x: offset)
    //                    .gesture(
    //                        DragGesture()
    //                            .onChanged { value in
    //                                if value.translation.width > 0 {
    //                                    offset = value.translation.width
    //                                }
    //                            }
    //                            .onEnded { value in
    //                                if value.translation.width > 30 {
    //                                    replyViewModel.startReplying(to: message)
    //                                }
    //                                withAnimation(.spring()) {
    //                                    offset = 0
    //                                }
    //                            }
    //                    )
    //
    //                if !isCurrentUser { Spacer() }
    //            }
    //        }
    //        .padding(.horizontal)
    //        .padding(.vertical, 2)
    //    }
    //
    //    private var messageContent: some View {
    //        Group {
    //            switch message.type {
    //            case .text:
    //                Text(message.text)
    //                    .padding(10)
    //                    .background(
    //                        RoundedRectangle(cornerRadius: 15)
    //                            .fill(isCurrentUser ? Color.primaryText : Color.grayLight)
    //                    )
    //                    .foregroundColor(isCurrentUser ? .white : .secondaryText)
    //
    //            case .photo:
    //                if let image = loadedImage {
    //                    Image(uiImage: image)
    //                        .resizable()
    //                        .scaledToFill()
    //                        .frame(width: 150, height: 150)
    //                        .clipped()
    //                        .cornerRadius(12)
    //                } else {
    //                    ProgressView()
    //                        .frame(width: 150, height: 150)
    //                        .onAppear {
    //                            if mediaCache[message.id] == nil {
    //                                fetchPhoto()
    //                            } else if let cachedImage = mediaCache[message.id] as? UIImage {
    //                                loadedImage = cachedImage
    //                            }
    //                        }
    //                }
    //
    //            case .video:
    //                if let url = videoURL {
    //                    VideoPlayer(player: AVPlayer(url: url))
    //                        .frame(width: 200, height: 200)
    //                        .cornerRadius(12)
    //                } else {
    //                    ProgressView()
    //                        .frame(width: 200, height: 200)
    //                        .onAppear {
    //                            if mediaCache[message.id] == nil {
    //                                fetchVideo()
    //                            } else if let cachedURL = mediaCache[message.id] as? URL {
    //                                videoURL = cachedURL
    //                            }
    //                        }
    //                }
    //
    //            case .audio:
    //                if let audioURL = audioURL {
    //                    AudioPlayerView(
    //                        audioURL: audioURL,
    //                        isPlaying: $isPlaying,
    //                        audioPlayer: $audioPlayer
    //                    )
    //                } else {
    //                    ProgressView()
    //                        .onAppear {
    //                            if mediaCache[message.id] == nil {
    //                                fetchAudio()
    //                            } else if let cachedURL = mediaCache[message.id] as? URL {
    //                                audioURL = cachedURL
    //                            }
    //                        }
    //                }
    //            case .match:
    //                Text("ii")
    //            }
    //        }
    //    }
    //
    //    // MARK: - Helper Functions
    //
    //    private func iconForMessageType(_ type: MessageType) -> String {
    //        switch type {
    //        case .text: return "text.bubble"
    //        case .photo: return "photo"
    //        case .video: return "video"
    //        case .audio: return "mic"
    //        case .match: return "person.2.fill"
    //        }
    //    }
    //
    //    private func previewTextForMessage(_ message: Message) -> String {
    //        switch message.type {
    //        case .text:
    //            return message.text.prefix(30) + (message.text.count > 30 ? "..." : "")
    //        case .photo:
    //            return "Foto"
    //        case .video:
    //            return "Vídeo"
    //        case .audio:
    //            return "Áudio"
    //        case .match:
    //            return "Match"
    //        }
    //
    //    }
    //
    //    // MARK: - Fetch Media with Caching
    //
    //    private func fetchPhoto() {
    //        guard let recordName = message.mediaURL else { return }
    //        let recordID = CKRecord.ID(recordName: recordName)
    //        let predicate = NSPredicate(format: "recordID == %@", recordID)
    //
    //        CloudKitService.shared.fetch(recordType: "Photo", predicate: predicate) { result in
    //            switch result {
    //            case .success(let records):
    //                if let record = records.first,
    //                   let asset = record["file"] as? CKAsset,
    //                   let fileURL = asset.fileURL,
    //                   let data = try? Data(contentsOf: fileURL),
    //                   let image = UIImage(data: data) {
    //                    DispatchQueue.main.async {
    //                        self.loadedImage = image
    //                        self.mediaCache[message.id] = image
    //                    }
    //                }
    //            case .failure(let error):
    //                print("Erro ao carregar foto: \(error.localizedDescription)")
    //            }
    //        }
    //    }
    //
    //    private func fetchVideo() {
    //        guard let recordName = message.mediaURL else { return }
    //        let recordID = CKRecord.ID(recordName: recordName)
    //        let predicate = NSPredicate(format: "recordID == %@", recordID)
    //
    //        CloudKitService.shared.fetch(recordType: "Video", predicate: predicate) { result in
    //            switch result {
    //            case .success(let records):
    //                if let record = records.first,
    //                   let asset = record["file"] as? CKAsset,
    //                   let fileURL = asset.fileURL {
    //
    //                    let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(
    //                        "fetched_video_\(UUID().uuidString).mov"
    //                    )
    //
    //                    do {
    //                        try FileManager.default.copyItem(at: fileURL, to: tempURL)
    //                        DispatchQueue.main.async {
    //                            self.videoURL = tempURL
    //                            self.mediaCache[message.id] = tempURL
    //                        }
    //                    } catch {
    //                        print("Erro ao copiar vídeo: \(error.localizedDescription)")
    //                    }
    //                }
    //            case .failure(let error):
    //                print("Erro ao carregar vídeo: \(error.localizedDescription)")
    //            }
    //        }
    //    }
    //
    //    private func fetchAudio() {
    //        guard let recordName = message.mediaURL else { return }
    //        let recordID = CKRecord.ID(recordName: recordName)
    //        let predicate = NSPredicate(format: "recordID == %@", recordID)
    //
    //        CloudKitService.shared.fetch(recordType: "Audio", predicate: predicate) { result in
    //            switch result {
    //            case .success(let records):
    //                if let record = records.first,
    //                   let asset = record["file"] as? CKAsset,
    //                   let fileURL = asset.fileURL {
    //
    //                    let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(
    //                        "fetched_audio_\(UUID().uuidString).m4a"
    //                    )
    //
    //                    do {
    //                        try FileManager.default.copyItem(at: fileURL, to: tempURL)
    //                        DispatchQueue.main.async {
    //                            self.audioURL = tempURL
    //                            self.mediaCache[message.id] = tempURL
    //                        }
    //                    } catch {
    //                        print("Erro ao copiar áudio: \(error.localizedDescription)")
    //                    }
    //                }
    //            case .failure(let error):
    //                print("Erro ao carregar áudio: \(error.localizedDescription)")
    //            }
    //        }
    //    }
    //}
    //
    //// Separate Audio Player View for better performance
    //struct AudioPlayerView: View {
    //    let audioURL: URL
    //    @Binding var isPlaying: Bool
    //    @Binding var audioPlayer: AVAudioPlayer?
    //
    //    var body: some View {
    //        Button(action: { toggleAudio() }) {
    //            HStack {
    //                Image(systemName: isPlaying ? "stop.circle.fill" : "play.circle.fill")
    //                    .resizable()
    //                    .frame(width: 30, height: 30)
    //                    .foregroundColor(.blue)
    //
    //                Text("Áudio")
    //                    .font(.system(size: 14))
    //                    .foregroundColor(.black)
    //            }
    //        }
    //    }
    //
    //    private func toggleAudio() {
    //        if isPlaying {
    //            audioPlayer?.stop()
    //            isPlaying = false
    //            return
    //        }
    //
    //        do {
    //            audioPlayer = try AVAudioPlayer(contentsOf: audioURL)
    //            audioPlayer?.delegate = AudioPlayerDelegateWrapper { self.isPlaying = false }
    //            audioPlayer?.prepareToPlay()
    //            audioPlayer?.play()
    //            isPlaying = true
    //        } catch {
    //            print("Erro ao reproduzir áudio: \(error)")
    //        }
    //    }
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
