//
//  MediaType.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 17/09/25.
//

import SwiftUI

enum MediaType {
    case photo(UIImage)
    case video(URL)
    case audio(URL)

    var recordType: String {
        switch self {
        case .photo: return "Photo"
        case .video: return "Video"
        case .audio: return "Audio"
        }
    }

    var fileExtension: String {
        switch self {
        case .photo: return "jpg"
        case .video: return "mov"   // AVCaptureMovieFileOutput gera .mov
        case .audio: return "m4a"   // se for AVAudioRecorder
        }
    }
}
