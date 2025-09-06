//
//  HardcoverBookCard.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 10/08/25.
//


import SwiftUI
import HardcoverAPI

struct MediaCard: View {
    var item: MediaItem
    
    private var detailText: String {
        item.details?
            .compactMap { $0 }
            .joined(separator: ", ") ?? ""
    }
    
    var body: some View {
        
        
        VStack(alignment: .leading, spacing: 12) {
            
            // MARK: - Header com owner + ícone discreto
            if let ownerName = item.owner?.name {
                HStack(spacing: 6) {
                    if let profilePic = item.owner?.profilePic {
                        Image(uiImage: profilePic)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 20, height: 20)
                            .clipShape(Circle())
                    } else {
                        Image(systemName: "person.circle.fill")
                            .foregroundStyle(.pink)
                            .frame(width: 20, height: 20)
                            .clipShape(Circle())
                    }
                    
                    Text(ownerName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                }
                .padding(.top, 15)
                .padding(.horizontal, 8)
                .accessibilityElement(children: .combine)
            }
            
            // MARK: - Conteúdo principal
            HStack(spacing: 12) {
                image
                details
            }
            .frame(height: 150)
            .padding(.horizontal, 15)
            .padding(.bottom, 15)
        }
        .background(
            RoundedRectangle(cornerRadius: 25)
                .fill(.thinMaterial)
                .shadow(color: .black.opacity(0.15), radius: 5, x: 0, y: 4)
        )
        .accessibilityElement(children: .combine)
    }
        
    
    @ViewBuilder
    private var image: some View {
        if let urlString = item.imageURL, let url = URL(string: urlString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .clipped()
                case .failure:
                    defaultImage
                @unknown default:
                    defaultImage
                }
            }
            .frame(width: 124, height: 124)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        } else {
            defaultImage
        }
    }
    
    private var defaultImage: some View {
        Image(systemName: "slash.circle")
            .resizable()
            .scaledToFit()
            .frame(width: 124, height: 124)
            .foregroundColor(.gray)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var details: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(item.displayName ?? "Unknown Title")
                .font(.headline)
                .lineLimit(2)
            
            if !detailText.isEmpty {
                Text(detailText)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            if let service = item.service, service != .unknown {
                Text(service.rawValue.capitalized)
                    .font(.caption)
                    .foregroundColor(.blue)
                    .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
