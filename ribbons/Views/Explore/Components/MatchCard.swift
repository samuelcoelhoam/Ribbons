//
//  MatchCard.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 02/09/25.
//

import SwiftUI

import SwiftUI

struct MatchCard: View {
    var match: MatchModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 40) {
                VStack {
                    if let profile = match.me.profilePic {
                        Image(uiImage: profile)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 60, height: 60)
                            .clipShape(Circle())
                    } else {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .frame(width: 60, height: 60)
                    }
                    
                    Text(match.me.name ?? "Você")
                        .font(.archivo(14, weight: .medium))
                        .lineLimit(1)
                }
                
                
                VStack(spacing: 8) {
                    GeometryReader { geometry in
                        CoverView(size: 200, item: match.media)
                            .position(x: geometry.size.width/2, y: geometry.size.height/2)
                            .scaleEffect(geometry.size.height / 210)
                    }
                    .frame(width: 80, height: 80)
                    
                    Text(match.media.displayName ?? "Unknown")
                        .font(.archivo(14, weight: .semiBold))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.accent)
                        .lineLimit(2)
                        .frame(width: 100)
                }
                
                VStack {
                    if let profile = match.friend.profilePic {
                        Image(uiImage: profile)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 60, height: 60)
                            .clipShape(Circle())
                    } else {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .frame(width: 60, height: 60)
                    }
                    
                    Text(match.friend.name ?? "Amigo")
                        .font(.archivo(14, weight: .medium))
                        .lineLimit(1)
                }
            }

            HStack(spacing: 20) {
                HStack(spacing: 12) {
                    ForEach(["🪩", "🤩", "😭", "👀"], id: \.self) { emoji in
                        Button(action: {
                            print(emoji)
                        }, label: {
                            Text(emoji).font(.body)
                        })
                            .buttonStyle(.plain)
                    }
                    
                    Button {
                        print("Abrir emojis")
                    } label: {
                        Image(systemName: "plus")
                            .foregroundStyle(.secondaryText)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 25)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .foregroundStyle(.accent)
                        .opacity(0.3)
                )
                
                Button {
                    print("Abrir chat")
                } label: {
                    Image(systemName: "message")
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .foregroundStyle(.accent)
                        .opacity(0.7)
                )
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.thinMaterial)
        )
        .padding(.horizontal, 8)
        
    }
}
