//
//  MatchReplyPreviewView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 22/09/25.
//

import SwiftUI

struct MatchReplyPreviewView: View {
    let match: Match
    let onCancel: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            // Título lateral + Card
            HStack(alignment: .center, spacing: 8) {
                
                // Barra + Texto "Match"
                ZStack (alignment: .topLeading){
                    VStack (alignment: .leading) {
                        
                        HStack {
                            Spacer()
                            Text("Match")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.accent)
                                .padding(.leading, 4)
                           
                        }
                        HStack() {
                            Spacer()
                            HStack(spacing: 24) {
                                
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
                                    .fill(Color.white.opacity(0.6))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                    )
                            )
                        }
                        
                    }
                    Button(action: onCancel) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                            .font(.system(size: 20))
                    }
                }
                VStack {
                    Capsule()
                        .fill(Color.accentColor)
                        .frame(width: 4, height: 156)
                }
            }
            
        }
    }
}
