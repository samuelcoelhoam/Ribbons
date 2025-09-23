//
//  HardcoverBookCard.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 10/08/25.
//


import SwiftUI
import HardcoverAPI
import CloudKit

struct MediaCard: View {
    var item: MediaItem
    
    private var detailText: String {
        item.details?.compactMap { $0 }.joined(separator: ", ") ?? ""
    }
    
    var body: some View {
            VStack(spacing: 0) {
                // MARK: - Header
                HeaderMediaView(item: item)
                    .padding(.horizontal, 15)
                    .padding(.top, 10)
                
                // MARK: - Main Content
                MainContentMediaView(item: item, detailText: detailText)
                    .padding(.horizontal)
                    .padding(.vertical, 12)
            }
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.white.opacity(0.3))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(.white, lineWidth: 1)
            )
        
    }
}
