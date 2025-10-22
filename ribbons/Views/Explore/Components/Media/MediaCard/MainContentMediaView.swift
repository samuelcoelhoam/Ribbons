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
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @EnvironmentObject private var chatListViewModel: ChatListViewModel

    var body: some View {
        HStack(alignment: .center, spacing: 5) {
            HStack {
                GeometryReader { geometry in
                    if item.service == .steam {
                        CoverView(size: geometry.size.width, item: item)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .clipped()
                            .position(x: geometry.frame(in: .local).midX,
                                      y: geometry.frame(in: .local).midY)
                    } else {
                        CoverView(size: 248, item: item)
                            .position(x: geometry.frame(in: .local).midX,
                                      y: geometry.frame(in: .local).midY)
                            .scaleEffect(geometry.size.height / 248)
                    }
                }
                .frame(width: 124, height: 124)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Album cover for \(item.displayName ?? "Unknown Title")")
            }
            
            .padding(.trailing, 5)
            
            VStack(alignment: .leading, spacing: 8) {
                Text(item.displayName ?? "Unknown Title")
                    .font(.archivo(18, weight: .medium))
                    .foregroundStyle(.secondaryText)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? 4 : 1)
                    .accessibilityLabel("Title: \(item.displayName ?? "Unknown Title")")
                
                if !detailText.isEmpty {
                    Text(detailText)
                        .font(.archivo(12, weight: .medium))
                        .foregroundColor(.secondary)
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? 4 : 1)
                        .accessibilityLabel("Details: \(detailText)")
                }
                
//                HStack {
//                    Image(systemName: "triangle.fill")
//                        .rotationEffect(.degrees(90))
//                        .font(.archivo(12, weight: .regular))
//                        .foregroundStyle(.primaryText)
//                        .accessibilityHidden(true)
//                    
//                    Text("\(item.playCount ?? 0) plays this week")
//                        .font(.archivo(12, weight: .regular))
//                        .foregroundStyle(.primaryText)
//                }
//                .padding(.top, 5)
//                .accessibilityElement(children: .combine)
//                .accessibilityLabel("\(item.playCount ?? 0) plays this week")
        
                
                FooterMediaView(item: item)
                
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: 190)
        .accessibilityElement(children: .contain)
        .accessibilityHint("Double tap to view more details")
        .accessibilityLabel(createAccessibilityLabel())
    }
    
    private func createAccessibilityLabel() -> String {
        var label = "Media item: \(item.displayName ?? "Unknown Title")"
        
        if !detailText.isEmpty {
            label += ". \(detailText)"
        }
        
        label += ". \(item.playCount ?? 0) plays this week"
        
        return label
    }
}
