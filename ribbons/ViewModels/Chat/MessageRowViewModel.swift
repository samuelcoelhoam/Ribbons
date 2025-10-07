//
//  MessageRowViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 06/10/25.
//


import Foundation
import SwiftUI
import AVFoundation

@MainActor
final class MessageRowViewModel: ObservableObject {
    @Published var image: UIImage? = nil
    @Published var videoURL: URL? = nil
    @Published var audioURL: URL? = nil
    @Published var isPlaying: Bool = false
    
    private var audioPlayer: AVAudioPlayer?
    private let loader = MediaLoader.shared
    
    func loadMediaIfNeeded(for message: Message) {
        guard let recordName = message.mediaURL else { return }
        switch message.type {
        case .photo:
            loader.loadImage(recordName: recordName) { [weak self] img in
                self?.image = img
            }
        case .video:
            loader.loadFileURL(recordName: recordName, recordType: "Video") { [weak self] url in
                self?.videoURL = url
            }
        case .audio:
            loader.loadFileURL(recordName: recordName, recordType: "Audio") { [weak self] url in
                self?.audioURL = url
            }
        default:
            break
        }
    }
    
    func toggleAudioPlayback() {
        guard let url = audioURL else { return }
        if isPlaying {
            audioPlayer?.stop()
            isPlaying = false
            return
        }
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.delegate = AudioPlayerDelegateWrapper { [weak self] in
                DispatchQueue.main.async { self?.isPlaying = false }
            }
            audioPlayer?.play()
            isPlaying = true
        } catch {
            print("Audio playback error: \(error)")
        }
    }
}