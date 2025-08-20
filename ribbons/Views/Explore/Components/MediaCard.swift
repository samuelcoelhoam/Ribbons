//
//  HardcoverBookCard.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 10/08/25.
//


import SwiftUI
import HardcoverAPI

struct MediaCard: View {
    var item: MediaItem
    
    private var detailText: String {
        item.details?
            .compactMap { $0 }
            .joined(separator: ", ") ?? ""
    }
    
    var body: some View {
        HStack(spacing: 12) {
            image
            
            details
        
        }
        .frame(height: 150)
        .padding(.vertical, 8)
    }
    
    @ViewBuilder
    private var image: some View {
        if let urlString = item.imageURL, let url = URL(string: urlString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                case .failure:
                    defaultImage
                @unknown default:
                    defaultImage
                }
            }
            .frame(width: 124, height: 124)
        } else {
            defaultImage
        }
    }
    
    private var defaultImage: some View {
        Image(systemName: "slash.circle")
            .resizable()
            .scaledToFit()
            .frame(width: 124, height: 124)
            .foregroundColor(.gray)
    }
    
    private var details: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(item.displayName ?? "Unknown Title")
                .font(.headline)
                .lineLimit(2)
            
            if !detailText.isEmpty {
                Text(detailText)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
