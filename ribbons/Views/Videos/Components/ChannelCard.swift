//
//  ChannelCard.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 14/08/25.
//

import Foundation
import SwiftUI

struct ChannelCard: View {
    var channel: Channel
    
    var body: some View {
        HStack(spacing: 12) {
            icon
            
            channelDetail
        }
        .frame(height: 150)
        .padding(.vertical, 8)
    }
    
    @ViewBuilder
    private var icon: some View {
        if let urlString = channel.icon, let url = URL(string: urlString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                case .failure:
                    defaultIcon
                @unknown default:
                    defaultIcon
                }
            }
            .frame(width: 100, height: 100)
            .clipShape(.circle)
        } else {
            defaultIcon
        }
    }
    
    private var defaultIcon: some View {
        Image(systemName: "person")
            .resizable()
            .scaledToFit()
            .frame(width: 100, height: 100)
            .foregroundColor(.gray)
    }
    
    private var channelDetail: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(channel.name ?? "Unknown Title")
                .font(.headline)
                .lineLimit(2)
            
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
