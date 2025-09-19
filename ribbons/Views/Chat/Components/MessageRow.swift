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
    let message: Message
    let currentUser: String
    
    @State private var loadedImage: UIImage?
    @State private var videoURL: URL?
    @State private var audioURL: URL?
    @State private var audioPlayer: AVAudioPlayer?
    @State private var isPlaying = false

    private var isCurrentUser: Bool {
        message.senderId == currentUser
    }
    
    var body: some View {
        HStack {
            if isCurrentUser { Spacer() }
            
            switch message.type {
            case .text:
                Text(message.text)
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 15)
                            .fill(isCurrentUser ? Color.blue.opacity(0.8) : Color.gray.opacity(0.2))
                    )
                    .foregroundColor(isCurrentUser ? .white : .black)
                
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
                        .onAppear { fetchPhoto() }
                }
                
            case .video:
                if let url = videoURL {
                    VideoPlayer(player: AVPlayer(url: url))
                        .frame(width: 200, height: 200)
                        .cornerRadius(12)
                } else {
                    ProgressView()
                        .frame(width: 200, height: 200)
                        .onAppear { fetchVideo() }
                }
                
            case .audio:
                if let audioURL = audioURL {
                    Button(action: { toggleAudio() }) {
                        Image(systemName: isPlaying ? "stop.circle.fill" : "play.circle.fill")
                            .resizable()
                            .frame(width: 30, height: 30)
                            .foregroundColor(.blue)
                    }
                } else {
                    ProgressView()
                        .onAppear { fetchAudio() }
                }
            }
            
            if !isCurrentUser { Spacer() }
        }
        .padding(.horizontal)
        .padding(.vertical, 2)
    }
    
    // MARK: - Fetch Photo
    private func fetchPhoto() {
        guard let recordName = message.mediaURL else { return }
        let recordID = CKRecord.ID(recordName: recordName)
        let predicate = NSPredicate(format: "recordID == %@", recordID)
        
        CloudKitService.shared.fetch(recordType: "Photo", predicate: predicate) { result in
            switch result {
            case .success(let records):
                if let record = records.first,
                   let asset = record["file"] as? CKAsset,
                   let fileURL = asset.fileURL,
                   let data = try? Data(contentsOf: fileURL),
                   let image = UIImage(data: data) {
                    DispatchQueue.main.async { self.loadedImage = image }
                }
            case .failure(let error):
                print("Erro ao carregar foto: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Fetch Video
    private func fetchVideo() {
        guard let recordName = message.mediaURL else { return }
        let recordID = CKRecord.ID(recordName: recordName)
        let predicate = NSPredicate(format: "recordID == %@", recordID)
        
        CloudKitService.shared.fetch(recordType: "Video", predicate: predicate) { result in
            switch result {
            case .success(let records):
                if let record = records.first,
                   let asset = record["file"] as? CKAsset,
                   let fileURL = asset.fileURL {
                    
                    let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(
                        "fetched_video_\(UUID().uuidString).mov"
                    )
                    
                    do {
                        try FileManager.default.copyItem(at: fileURL, to: tempURL)
                        DispatchQueue.main.async { self.videoURL = tempURL }
                    } catch {
                        print("Erro ao copiar vídeo: \(error.localizedDescription)")
                    }
                }
            case .failure(let error):
                print("Erro ao carregar vídeo: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Fetch Audio
    private func fetchAudio() {
        guard let recordName = message.mediaURL else { return }
        let recordID = CKRecord.ID(recordName: recordName)
        let predicate = NSPredicate(format: "recordID == %@", recordID)
        
        CloudKitService.shared.fetch(recordType: "Audio", predicate: predicate) { result in
            switch result {
            case .success(let records):
                if let record = records.first,
                   let asset = record["file"] as? CKAsset,
                   let fileURL = asset.fileURL {
                    
                    let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(
                        "fetched_audio_\(UUID().uuidString).m4a"
                    )
                    
                    do {
                        try FileManager.default.copyItem(at: fileURL, to: tempURL)
                        DispatchQueue.main.async {
                            self.audioURL = tempURL
                        }
                    } catch {
                        print("Erro ao copiar áudio: \(error.localizedDescription)")
                    }
                }
            case .failure(let error):
                print("Erro ao carregar áudio: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Audio Control
    private func toggleAudio() {
        guard let audioURL = audioURL else { return }
        
        if isPlaying {
            audioPlayer?.stop()
            isPlaying = false
            return
        }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: audioURL)
            audioPlayer?.delegate = AudioPlayerDelegateWrapper { self.isPlaying = false }
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
            isPlaying = true
        } catch {
            print("Erro ao reproduzir áudio: \(error)")
        }
    }
}

// Helper para AVAudioPlayer delegate
private class AudioPlayerDelegateWrapper: NSObject, AVAudioPlayerDelegate {
    let onFinish: () -> Void
    init(onFinish: @escaping () -> Void) { self.onFinish = onFinish }
    
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        onFinish()
    }
}
//struct MessageRow: View {
//    let message: Message
//    let currentUser: String
//    
//    @State private var loadedImage: UIImage?
//    @State private var videoURL: URL?
//    @State private var audioPlayer: AVAudioPlayer?
//    @State private var isPlaying = false
//
//    
//    private var isCurrentUser: Bool {
//        message.senderId == currentUser
//    }
//    
//    var body: some View {
//        HStack {
//            if isCurrentUser { Spacer() }
//            
//            if message.type == .photo {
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
//                            fetchPhoto()
//                        }
//                }
//            } else if message.type == .video {
//                if let url = videoURL {
//                    VideoPlayer(player: AVPlayer(url: url))
//                        .frame(width: 200, height: 200)
//                        .cornerRadius(12)
//                } else {
//                    ProgressView()
//                        .frame(width: 200, height: 200)
//                        .onAppear {
//                            fetchVideo()
//                        }
//                }
//            } else if message.type == .audio {
//                Button(action: {
//                    playAudio(url: message.mediaURL)
//                }) {
//                    Image(systemName: isPlaying ? "stop.circle.fill" : "play.circle.fill")
//                        .resizable()
//                        .frame(width: 30, height: 30)
//                        .foregroundColor(.blue)
//                }
//            } else {
//                Text(message.text)
//                    .padding(10)
//                    .background(
//                        RoundedRectangle(cornerRadius: 15)
//                            .fill(isCurrentUser ? Color.blue.opacity(0.8) : Color.gray.opacity(0.2))
//                    )
//                    .foregroundColor(isCurrentUser ? .white : .black)
//            }
//            
//            if !isCurrentUser { Spacer() }
//        }
//        .padding(.horizontal)
//        .padding(.vertical, 2)
//    }
//    
//    private func fetchPhoto() {
//        guard let recordName = message.mediaURL else { return }
//        let recordID = CKRecord.ID(recordName: recordName)
//        let predicate = NSPredicate(format: "recordID == %@", recordID)
//        
//        CloudKitService.shared.fetch(
//            recordType: "Photo",
//            predicate: predicate
//        ) { result in
//            switch result {
//            case .success(let records):
//                if let record = records.first,
//                   let asset = record["file"] as? CKAsset,
//                   let fileURL = asset.fileURL,
//                   let data = try? Data(contentsOf: fileURL),
//                   let image = UIImage(data: data) {
//                    
//                    DispatchQueue.main.async {
//                        self.loadedImage = image
//                    }
//                } else {
//                    print("⚠️ Nenhuma foto encontrada para recordName: \(recordName)")
//                }
//                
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
//        CloudKitService.shared.fetch(
//            recordType: "Video",
//            predicate: predicate
//        ) { result in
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
//                        }
//                    } catch {
//                        print("Erro ao copiar vídeo: \(error.localizedDescription)")
//                    }
//                } else {
//                    print("⚠️ Nenhum vídeo encontrado para recordName: \(recordName)")
//                }
//                
//            case .failure(let error):
//                print("Erro ao carregar vídeo: \(error.localizedDescription)")
//            }
//        }
//    }
//    private func playAudio(url: URL) {
//            if isPlaying {
//                audioPlayer?.stop()
//                isPlaying = false
//                return
//            }
//
//            do {
//                let data = try Data(contentsOf: url)
//                let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".m4a")
//                try data.write(to: tempURL)
//
//                audioPlayer = try AVAudioPlayer(contentsOf: tempURL)
//                audioPlayer?.delegate = AVPlayerDelegateWrapper(onFinish: {
//                    isPlaying = false
//                })
//                audioPlayer?.prepareToPlay()
//                audioPlayer?.play()
//                isPlaying = true
//            } catch {
//                print("Erro ao reproduzir áudio: \(error)")
//            }
//        }
//    
////    private func fetchAudio() {
////            guard let recordName = message.mediaURL else { return }
////            let recordID = CKRecord.ID(recordName: recordName)
////            let predicate = NSPredicate(format: "recordID == %@", recordID)
////            
////            CloudKitService.shared.fetch(recordType: "Audio", predicate: predicate) { result in
////                switch result {
////                case .success(let records):
////                    if let record = records.first,
////                       let asset = record["file"] as? CKAsset,
////                       let fileURL = asset.fileURL {
////                        
////                        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(
////                            "fetched_audio_\(UUID().uuidString).m4a"
////                        )
////                        
////                        do {
////                            try FileManager.default.copyItem(at: fileURL, to: tempURL)
////                            DispatchQueue.main.async {
////                                self.audioURL = tempURL
////                                self.audioPlayer = AVPlayer(url: tempURL)
////                            }
////                        } catch {
////                            print("Erro ao copiar áudio: \(error.localizedDescription)")
////                        }
////                    } else {
////                        print("⚠️ Nenhum áudio encontrado para recordName: \(recordName)")
////                    }
////                case .failure(let error):
////                    print("Erro ao carregar áudio: \(error.localizedDescription)")
////                }
////            }
////        }
//        
//        // MARK: - Audio Control
//        
////        private func toggleAudio() {
////            guard let player = audioPlayer else { return }
////            
////            if isPlaying {
////                player.pause()
////                isPlaying = false
////            } else {
////                player.seek(to: .zero)
////                player.play()
////                isPlaying = true
////            }
////        }
//}
private class AVPlayerDelegateWrapper: NSObject, AVAudioPlayerDelegate {
    let onFinish: () -> Void
    init(onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        onFinish()
    }
}
