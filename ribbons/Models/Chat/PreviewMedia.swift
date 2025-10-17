//
//  PreviewMedia.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 17/09/25.
//

import AVFoundation
import UIKit
import SwiftUI

class PreviewMedia: ObservableObject, Identifiable, Equatable {
    let id = UUID()
    @Published var image: UIImage?
    let videoURL: URL?
    var player: AVPlayer?
    
    var isVideo: Bool {
            return videoURL != nil
        }
    
    init(image: UIImage) {
        self.image = image
        self.videoURL = nil
        self.player = nil
    }
    
    init(videoURL: URL) {
        self.image = nil
        self.videoURL = videoURL
        self.player = AVPlayer(url: videoURL)
    }
    static func == (lhs: PreviewMedia, rhs: PreviewMedia) -> Bool {
            lhs.id == rhs.id
        }
}
