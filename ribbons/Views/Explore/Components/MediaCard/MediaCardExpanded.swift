//
//  MediaCardExpanded.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 29/09/25.
//

import SwiftUI
import CloudKit

struct MediaCardExpanded: View {
    var item: MediaItem
    @EnvironmentObject var userRepository: UserRepository
    @Environment(\.dynamicTypeSize) var dynamicTypeSize
    
    private var detailText: String {
        item.details?.compactMap { $0 }.joined(separator: ", ") ?? ""
    }
    
    var body: some View {
        VStack(spacing: 15) {
            
            VStack {
                
                HeaderMediaView(item: item)
                    .padding(.horizontal, 15)
                    .padding(.top, 10)
                
                GeometryReader { geometry in
                    if item.service == .steam {
                        CoverView(size: geometry.size.width, item: item)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .clipped()
                            .position(x: geometry.frame(in: .local).midX,
                                      y: geometry.frame(in: .local).midY)
                    } else {
                        CoverView(size: 200, item: item)
                            .position(x: geometry.frame(in: .local).midX,
                                      y: geometry.frame(in: .local).midY)
                            .scaleEffect(geometry.size.height / 210)
                    }
                }
                .frame(width: 150, height: 150)
                .padding()
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Album cover for \(item.displayName ?? "Unknown Title")")
                
                Text(item.displayName ?? "Unknown Title")
                    .font(.archivo(18, weight: .medium))
                    .foregroundStyle(.secondaryText)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? 4 : 2)
                    .accessibilityLabel("Title: \(item.displayName ?? "Unknown Title")")
                
                if !detailText.isEmpty {
                    Text(detailText)
                        .font(.archivo(16, weight: .medium))
                        .foregroundColor(.secondary)
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? 4 : 2)
                        .accessibilityLabel("Details: \(detailText)")
                    
                }
                
                HStack {
                    Image(systemName: "triangle.fill")
                        .rotationEffect(.degrees(90))
                        .font(.archivo(12, weight: .regular))
                        .foregroundStyle(.primaryText)
                        .accessibilityHidden(true)
                    
                    Text("\(item.playCount ?? 0) plays this week.")
                        .font(.archivo(12, weight: .regular))
                        .foregroundStyle(.primaryText)
                }
                .padding(.top, 5)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(item.playCount ?? 0) plays this week")
            }
            .padding(30)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.white.opacity(0.3))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(.white, lineWidth: 1)
            )
            
            FooterMediaView(item: item)
            
        }
        .padding(.horizontal, 40)
    }
}

#Preview {
    let user = User(
        userId: CKRecord.ID().recordName,
        email: "test@example.com",
        name: "Sabrina",
        profilePic: UIImage(named: "music-ShortNSweet"),
        interests: []
    )
    
    let interest = InterestItem(owner: user, recordID: CKRecord.ID(), id: "", displayName: "My Chemical Romance", details: ["Emo"], imageURL: "https://www.emp-online.com/dw/image/v2/BBQV_PRD/on/demandware.static/-/Sites-master-emp/default/dw46b9c038/images/4/2/9/9/429990.jpg?sfrm=png", service: .appleMusic, category: .album, date: Date.now)
    
    MediaCardExpanded(item: interest)
}
