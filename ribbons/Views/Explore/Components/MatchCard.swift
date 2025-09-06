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
        HStack(spacing: 36) {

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
                    .font(.caption)
                    .lineLimit(1)
            }
            
            VStack(spacing: 8) {
                if let urlString = match.media.imageURL, let url = URL(string: urlString) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            ProgressView()
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 100)
                                .cornerRadius(12)
                        case .failure:
                            defaultImage
                        @unknown default:
                            defaultImage
                        }
                    }
                } else {
                    defaultImage
                }
                
                Text(match.media.displayName ?? "Unknown")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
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
                    .font(.caption)
                    .lineLimit(1)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.thickMaterial)
        )
        .padding(.horizontal)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Match")
        .accessibilityHint"Match between you and \(String(reflecting: match.friend.name))")
    }
    
    private var defaultImage: some View {
        Image(systemName: "photo")
            .resizable()
            .scaledToFit()
            .frame(width: 100, height: 100)
            .foregroundColor(.gray)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
    }
}
