//
//  MediaCardExpanded.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 29/09/25.
//

import SwiftUI
import CloudKit

struct MediaCardExpanded: View {
    @State var item: MediaItem
    @EnvironmentObject var userRepository: UserRepository
    @Environment(\.dynamicTypeSize) var dynamicTypeSize
    
    private var detailText: String {
        item.details?.compactMap { $0 }.joined(separator: ", ") ?? ""
    }
    
    var body: some View {
        VStack(spacing: 10) {
            
            VStack {
                HeaderMediaView(item: item)
                    .padding(.horizontal, 5)
                    .padding(.top, 3)
                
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
                    .lineLimit(nil)
                    .multilineTextAlignment(.center)
                    .accessibilityLabel("Title: \(item.displayName ?? "Unknown Title")")
                    .padding(.bottom, 5)
                
                if !detailText.isEmpty {
                    Text(detailText)
                        .font(.archivo(16, weight: .medium))
                        .foregroundColor(.secondary)
                        .lineLimit(nil)
                        .multilineTextAlignment(.center)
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
            FooterMediaExpandedView(item: item)
                .padding(.horizontal, 35)
            
        }
        .padding(.horizontal, 40)
    }
}

struct FooterMediaExpandedView: View {
    @State var item: MediaItem
    @EnvironmentObject var userRepository: UserRepository
    @State private var editingComment = false
    @State private var newComment: String = ""
    
    var isOwner: Bool {
        guard let currentUser = userRepository.currentUserModel else { return false }
        return item.owner?.recordID == currentUser.recordID
    }
    
    var body: some View {
        HStack {
            if isOwner {
                // Sou o dono do item
                if let comment = item.comment, !comment.isEmpty {
                    ExpandedCommentView(comment: comment)
                        .onTapGesture {
                            editingComment = true
                            newComment = comment
                        }
                } else {
                    if editingComment {
                        TextField("Add a comment...", text: $newComment, onCommit: {
                            saveComment(newComment)
                        })
                        .font(.archivo(16, weight: .regular))
                        .foregroundStyle(.secondaryText.opacity(1.5))
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .padding(.horizontal, 12)
                        .frame(height: 40)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            Capsule()
                                .fill(Color.primaryText.opacity(0.2))
                        )
                    } else {
                        Button {
                            editingComment = true
                        } label: {
                            ExpandedCommentCapsule {
                                HStack {
                                    Text("Add comment...")
                                        .font(.archivo(16, weight: .regular))
                                        .foregroundStyle(.secondaryText.opacity(1.5))
                                        .lineLimit(1)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            } else {
                // Não sou o dono do item
                if let comment = item.comment, !comment.isEmpty {
                    HStack {
                        ExpandedCommentView(comment: comment)
                        
                        Button {
                            print("abrir chat")
                        } label: {
                            Image(systemName: "message")
                                .foregroundStyle(.white)
                        }
                        .padding(.vertical, 10)
                        .padding(.horizontal, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .foregroundStyle(.accent.opacity(0.5))
                                .shadow(radius: 2)
                        )
                    }
                } else {
                    HStack(spacing: 15) {
                        ForEach(["🤩", "😤" , "😍", "👀", "✌️"], id: \.self) { emoji in
                            Button { print(emoji) } label: {
                                Text(emoji).font(.system(size: 20))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 10)
                    .background(
                        Capsule()
                            .foregroundStyle(.accent.opacity(0.2))
                            .shadow(radius: 2)
                    )
                    
                    Spacer()
                    
                    Button {
                        print("abrir chat")
                    } label: {
                        Image(systemName: "message")
                            .foregroundStyle(.white)
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 15)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .foregroundStyle(.accent.opacity(0.5))
                            .shadow(radius: 2)
                    )
                }
            }
        }
    }
    
    private func saveComment(_ text: String) {
        userRepository.updateComment(for: item as! InterestItem, newComment: text) { success in
            if success {
                item.comment = text
                editingComment = false
            }
        }
    }
}
