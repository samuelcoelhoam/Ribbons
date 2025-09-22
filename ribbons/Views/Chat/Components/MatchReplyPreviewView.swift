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
        VStack(alignment: .leading, spacing: 24) {
            HStack {
                Spacer()
                Button(action: onCancel) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                        .font(.system(size: 20))
                }
            }
            HStack(spacing: 40) {
                
                VStack {
                    
                    
                    if let profile = match.users.first?.profilePic {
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
                        .frame(width: 80, height: 80)
                        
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
                            .frame(width: 60, height: 60)
                            .clipShape(Circle())
                    } else {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .frame(width: 60, height: 60)
                    }
                    
                    Text(match.users.last?.name ?? "Amigo")
                        .font(.archivo(14, weight: .medium))
                        .lineLimit(1)
                }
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
