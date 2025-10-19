//
//  MatchReplyPreviewView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 22/09/25.
//

import SwiftUI

struct MatchReplyPreviewView: View {
    let match: Match
    let isOwner: Bool
    let onCancel: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            // Título lateral + Card
            HStack(alignment: .center, spacing: 8) {
                
                if !isOwner {
                    VStack {
                        Capsule()
                            .fill(Color.accentColor)
                            .frame(width: 4, height: 152)
                    }
                }
                // Barra + Texto "Match"
                ZStack (alignment: .topLeading){
                    VStack (alignment: isOwner ? .trailing : .leading) {
                        
                        HStack {
                            Text("Match")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.accent)
                                .padding(.leading, 4)
                            
                        }
                        HStack(spacing: 12) {
                            
                            VStack () {
                                if let profile = match.users.first?.profilePic {
                                    Image(uiImage: profile)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 48, height: 48)
                                        .clipShape(Circle())
                                } else {
                                    Image(systemName: "person.circle.fill")
                                        .resizable()
                                        .frame(width: 48, height: 48)
                                }
                                
                                Text(match.users.first?.name ?? "Você")
                                    .font(.archivo(14, weight: .medium))
                                    .lineLimit(1)
                            }
                            
                            
                            VStack(spacing: 8) {
                                if let item = match.interests.first {
                                    GeometryReader { geometry in
                                        CoverView(size: 200, item: item)
                                            .position(x: geometry.size.width/2, y: geometry.size.height/2)
                                            .scaleEffect(geometry.size.height / 210)
                                    }
                                    .frame(width: 48, height: 48)
                                    
                                    Text(match.interests.first?.displayName ?? "Unknown")
                                        .font(.archivo(14, weight: .semiBold))
                                        .multilineTextAlignment(.center)
                                        .foregroundStyle(.accent)
                                        .lineLimit(2)
                                        .frame(width: 100)
                                }
                            }
                            
                            VStack {
                                if let profile = match.users.last?.profilePic {
                                    Image(uiImage: profile)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 48, height: 48)
                                        .clipShape(Circle())
                                } else {
                                    Image(systemName: "person.circle.fill")
                                        .resizable()
                                        .frame(width: 48, height: 48)
                                }
                                
                                Text(match.users.last?.name ?? "Amigo")
                                    .font(.archivo(14, weight: .medium))
                                    .lineLimit(1)
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.white, lineWidth: 1)
                                        .padding(.horizontal, 1)
                                )
                        )
                        
                        
                    }
                }
                if isOwner {
                    VStack {
                        Capsule()
                            .fill(Color.accentColor)
                            .frame(width: 4, height: 152)
                    }
                }
            }
            
        }
    }
}
