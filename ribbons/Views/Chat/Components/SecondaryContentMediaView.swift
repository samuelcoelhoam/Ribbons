//
//  MainContentMediaView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 09/10/25.
//


//
//  MainContentMediaView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/09/25.
//

import SwiftUI

struct SecondaryContentMediaView: View {
    var item: MediaItem
    var detailText: String
    
    @Environment(\.dynamicTypeSize) var dynamicTypeSize
    @EnvironmentObject var exploreViewModel: ExploreViewModel

    var body: some View {
        HStack(spacing: 8) {
            ZStack {
                GeometryReader { geometry in
                    if item.service == .steam {
                        CoverView(size: geometry.size.width, item: item)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .clipped()
                            .position(x: geometry.frame(in: .local).midX,
                                      y: geometry.frame(in: .local).midY)
                    } else {
                        CoverView(size: 140, item: item)
                            .position(x: geometry.frame(in: .local).midX,
                                      y: geometry.frame(in: .local).midY)
                            .scaleEffect(geometry.size.height / 180)
                    }
                }
                .frame(width: 100, height: 100)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Album cover for \(item.displayName ?? "Unknown Title")")
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(item.displayName ?? "Unknown Title")
                    .font(.archivo(13, weight: .medium))
                    .foregroundStyle(.secondaryText)
                    .lineLimit(1)
                    .accessibilityLabel("Title: \(item.displayName ?? "Unknown Title")")
                    .frame(width: 100, alignment: .leading)
                
                if !detailText.isEmpty {
                    Text(detailText)
                        .font(.archivo(9, weight: .medium))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                        .frame(width: 100, alignment: .leading)
                        .accessibilityLabel("Details: \(detailText)")
                        .padding(.top,6)
                        .padding(.bottom, 8)
                }
                
                HStack (spacing: 6) {
                    Image(systemName: "triangle.fill")
                        .rotationEffect(.degrees(90))
                        .font(.archivo(9, weight: .regular))
                        .foregroundStyle(.primaryText)
                        .accessibilityHidden(true)
                    
                    Text("\(item.playCount ?? 0) plays this week")
                        .font(.archivo(9, weight: .regular))
                        .foregroundStyle(.primaryText)
                        .lineLimit(1)
                        .frame(width: 100, alignment: .leading)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(item.playCount ?? 0) plays this week")
                
            }
        }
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
