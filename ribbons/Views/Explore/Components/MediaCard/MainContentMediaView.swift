//
//  MainContentMediaView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/09/25.
//

import SwiftUI

struct MainContentMediaView: View {
    var item: MediaItem
    var detailText: String
    
    @Environment(\.dynamicTypeSize) var dynamicTypeSize
    
    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            GeometryReader { geometry in CoverView(size: 200, item: item) .position(x: geometry.frame(in: .local).midX, y: geometry.frame(in: .local).midY) .scaleEffect(geometry.size.height / 210) } .frame(width: 120, height: 120) .padding()
            
            VStack(alignment: .leading, spacing: 8) {
                Text(item.displayName ?? "Unknown Title")
                    .font(.archivo(18, weight: .medium))
                    .foregroundStyle(.secondaryText)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? 4 : 2)
                
                if !detailText.isEmpty {
                    Text(detailText)
                        .font(.archivo(16, weight: .medium))
                        .foregroundColor(.secondary)
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? 4 : 2)
                }
                
                HStack {
                    Image(systemName: "triangle.fill")
                        .rotationEffect(.degrees(90))
                        .font(.archivo(12, weight: .regular))
                        .foregroundStyle(.primaryText)
                    Text("\(item.playCount ?? 0) plays this week.")
                        .font(.archivo(12, weight: .regular))
                        .foregroundStyle(.primaryText)
                }
                .padding(.top, 5)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
        }
    }
}
