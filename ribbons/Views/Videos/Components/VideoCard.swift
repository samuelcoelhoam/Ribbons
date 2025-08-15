//
//  HardcoverBookCard.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 10/08/25.
//


import SwiftUI

struct VideoCard: View {
    var video: Video
    
    var body: some View {
        HStack(spacing: 12) {
            thumbnail
            
            videoDetails
            
            favoriteButton
        }
        .frame(height: 150)
        .padding(.vertical, 8)
    }
    
    @ViewBuilder
    private var thumbnail: some View {
        if let urlString = video.thumbnail, let url = URL(string: urlString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                case .failure:
                    defaultVideoThumbnail
                @unknown default:
                    defaultVideoThumbnail
                }
            }
            .frame(width: 150, height: 100)
        } else {
            defaultVideoThumbnail
        }
    }
    
    private var defaultVideoThumbnail: some View {
        Image(systemName: "video.bubble")
            .resizable()
            .scaledToFit()
            .frame(width: 150, height: 100)
            .foregroundColor(.gray)
    }
    
    private var videoDetails: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(video.title ?? "Unknown Title")
                .font(.headline)
                .lineLimit(2)
            

            Text(video.channel?.name ?? "Unknown Channel")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var favoriteButton: some View {
        Button {
            print("Video favorited: \(video.title ?? "")")
        } label: {
            Image(systemName: "heart")
                .symbolVariant(.fill)
                .foregroundColor(.pink)
                .frame(width: 44, height: 44)
        }
    }
}
