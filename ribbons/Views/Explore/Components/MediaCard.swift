//
//  HardcoverBookCard.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 10/08/25.
//


import SwiftUI
import HardcoverAPI
import CloudKit

struct MediaCard: View {
    var item: MediaItem
    
    private var detailText: String {
        item.details?
            .compactMap { $0 }
            .joined(separator: ", ") ?? ""
    }
    
    var body: some View {
        
        
        VStack(alignment: .leading, spacing: 12) {
            if let ownerName = item.owner?.name {
            // MARK: - Cabeçalho
                HStack(spacing: 6) {
                    if let profilePic = item.owner?.profilePic {
                        Image(uiImage: profilePic)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 25, height: 25)
                            .clipShape(Circle())
                            .padding(.leading)
                    } else {
                        Image(systemName: "person.circle.fill")
                            .foregroundStyle(.pink)
                            .frame(width: 25, height: 25)
                            .clipShape(Circle())
                            .padding(.leading)
                    }
                    
                    Text("**\(ownerName)** \(item.category.action)")
                        .font(.archivo(14, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    if let service = item.service {
                        Image("\(service)")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                            .padding(.horizontal)
                    }
                }
                .padding(.top, 15)
                .padding(.horizontal, 8)
            } else {
                
                Spacer()
                
                if let service = item.service {
                    Image("\(service)")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .padding(.horizontal)
                }
                
            }
            
            // MARK: - Conteúdo principal
            HStack(alignment: .center) {
                GeometryReader { geometry in
                    CoverView(size: 200, item: item)
                        .position(x: geometry.frame(in: .local).midX, y: geometry.frame(in: .local).midY)
                        .scaleEffect(geometry.size.height / 210)

                }
                .frame(width: 120, height: 120)
                .padding()
                
                    
                VStack(alignment: .leading, spacing: 8) {
                    Text(item.displayName ?? "Unknown Title")
                        .font(.archivo(18, weight: .medium))
                        .foregroundStyle(.secondaryText)
                        .lineLimit(2)
                    
                    if !detailText.isEmpty {
                        Text(detailText)
                            .font(.archivo(14, weight: .regular))
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                    //TODO: INSERIR PLAYS NO DATABASE
                    HStack {
                        Image(systemName: "triangle.fill")
                            .rotationEffect(Angle(degrees: 90))
                            .font(.archivo(12, weight: .regular))
                            .foregroundStyle(.primaryText)
                        Text("16 plays this week")
                            .font(.archivo(12, weight: .regular))
                            .foregroundStyle(.primaryText)
                    }
                    .padding(.top, 5)
                    
                    //TODO: MODIFICAR QUANDO TIVER REAÇÃO DE VDD
                    HStack(spacing: 8) {
                        ForEach(["🤩", "😭", "👀"], id: \.self) { emoji in
                            Button {
                                print(emoji)
                            } label: {
                                Text(emoji)
                                    .font(.body)
                            }
                            .buttonStyle(.plain)
                            .padding(.horizontal, 14)
                        }
                        
//                        Button {
//                            print("Abrir emojis")
//                        } label: {
//                            Image(systemName: "plus")
//                                .foregroundStyle(.secondaryText)
//                        }
//                        .buttonStyle(.plain)
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 10)
                    .background(
                        Capsule()
                            .foregroundStyle(.accent)
                            .opacity(0.3)
                    )
                }
                .padding(.bottom)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(height: 150)
            .padding(.leading, 15)
            .padding(.trailing, 5)
            .padding(.bottom, 15)
        }
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
            
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white, lineWidth: 1)
        )
    }
}

#Preview {
    MediaCard(item: InterestItem(owner: nil, recordID: CKRecord.ID(), id: "", displayName: "Cult of The Lamb", details: ["Roguelike"], imageURL: "https://upload.wikimedia.org/wikipedia/en/d/d4/Cult_of_the_Lamb_Key_Art.png", service: .steam, category: .game, date: Date.now))
}
