//
//  MediaThumbnailView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 17/09/25.
//

import SwiftUI

struct MediaThumbnailView: View {
    var media: PreviewMedia
    var body: some View {
        ZStack {
            if let img = media.image {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
            } else if let _ = media.videoURL {
                ZStack {
                    Color.black
                    Image(systemName: "play.circle.fill")
                        .foregroundColor(.ourWhite)
                        .font(.system(size: 24))
                }
            } else {
                Color.gray
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.ourWhite, lineWidth: 1))
        .clipped()
    }
}
