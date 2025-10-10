//
//  FooterMediaView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/09/25.
//

import SwiftUI

struct FooterMediaView: View {
    @State var item: MediaItem
    @EnvironmentObject var userRepository: UserRepository
    @State private var editingComment = false
    @State private var newComment: String = ""
    @EnvironmentObject var exploreViewModel: ExploreViewModel

    let chatService = ChatService.shared
    @State private var navigateToChat = false
    @State private var targetChat: Chat?
    @State var ownerID: String
    @State private var tappedEmoji: String?

    var isOwner: Bool {
        guard let currentUser = userRepository.currentUserModel else { return false }
        return item.owner?.recordID == currentUser.recordID
    }
    
    init(item: MediaItem) {
        self.item = item
        self.ownerID = item.owner?.recordID.recordName ?? " "
    }
    
    var body: some View {
        NavigationStack {
            HStack {
                if isOwner {
                    // Sou o dono do item
                    if let comment = item.comment, !comment.isEmpty {
                        CommentView(comment: comment)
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
                                CommentCapsule {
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
                            CommentView(comment: comment)
                            
                            Button {
                                openOrCreateChat()
                            } label: {
                                Image(systemName: "message")
                                    .foregroundStyle(.white)
                            }
                            .padding(.vertical, 10)
                            .padding(.horizontal, 15)
                            .background(
                                Capsule()
                                    .foregroundStyle(.accent.opacity(0.5))
                                    .shadow(radius: 2)
                            )
                        }
                    } else {
                        HStack(spacing: 15) {
                            ForEach(["🤩", "👀", "🥰"], id: \.self) { emoji in
                                GeometryReader { geo in
                                    ZStack {
                                        Button {
                                            let frame = geo.frame(in: .global)
                                            exploreViewModel.explode(emoji: emoji, from: frame)
                                            
                                            tappedEmoji = emoji
                                            if let chat = chatService.chats.first(where: { $0.userIds.contains(ownerID) }) {
                                                chatService.sendReplyInterest(text: tappedEmoji ?? "", to: chat, repliedToInterest: item)
                                            }
                                        } label: {
                                            Text(emoji).font(.system(size: 22))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .sensoryFeedback(.success, trigger: tappedEmoji)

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
                            openOrCreateChat()
                        } label: {
                            Image(systemName: "message")
                                .foregroundStyle(.white)
                        }
                        .padding(.vertical, 10)
                        .padding(.horizontal, 15)
                        .background(
                            Capsule()
                                .foregroundStyle(.accent.opacity(0.5))
                                .shadow(radius: 2)
                        )
                    }
                }
            }
            .navigationDestination(isPresented: $navigateToChat) {
                if let chat = chatService.chats.first(where: { $0.userIds.contains(ownerID) }) {
                    ChatView(chat: chat, item: item)
                        .environmentObject(chatService)
                        .environmentObject(exploreViewModel)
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

//struct FooterMediaExpandedView: View {
//    @State var item: MediaItem
//    @EnvironmentObject var userRepository: UserRepository
//    @State private var editingComment = false
//    @State private var newComment: String = ""
//    
//    var isOwner: Bool {
//        guard let currentUser = userRepository.currentUserModel else { return false }
//        return item.owner?.recordID == currentUser.recordID
//    }
//    
//    var body: some View {
//        HStack {
//            if isOwner {
//                // Sou o dono do item
//                if let comment = item.comment, !comment.isEmpty {
//                    CommentView(comment: comment)
//                        .onTapGesture {
//                            editingComment = true
//                            newComment = comment
//                        }
//                } else {
//                    if editingComment {
//                        TextField("Add a comment...", text: $newComment, onCommit: {
//                            saveComment(newComment)
//                        })
//                        .font(.archivo(16, weight: .regular))
//                        .foregroundStyle(.secondaryText)
//                        .lineLimit(1)
//                        .truncationMode(.tail)
//                        .padding(.horizontal, 12)
//                        .frame(height: 40)
//                        .frame(maxWidth: .infinity, alignment: .leading)
//                        .background(
//                            Capsule()
//                                .fill(Color.primaryText.opacity(0.2))
//                        )
//                    } else {
//                        Button {
//                            editingComment = true
//                        } label: {
//                            CommentCapsule {
//                                HStack {
//                                    Text("Add comment...")
//                                        .font(.archivo(12, weight: .regular))
//                                        .foregroundStyle(.secondaryText)
//                                        .lineLimit(1)
//                                }
//                            }
//                        }
//                        .buttonStyle(.plain)
//                    }
//                }
//            } else {
//                // Não sou o dono do item
//                if let comment = item.comment, !comment.isEmpty {
//                    HStack {
//                        CommentView(comment: comment)
//                        
//                        Button {
//                            print("abrir chat")
//                        } label: {
//                            Image(systemName: "message")
//                                .foregroundStyle(.white)
//                        }
//                        .padding(.vertical, 10)
//                        .padding(.horizontal, 15)
//                        .background(
//                            Capsule()
//                                .foregroundStyle(.accent.opacity(0.5))
//                                .shadow(radius: 2)
//                        )
//                    }
//                } else {
//                    HStack(spacing: 15) {
//                        ForEach(["🤩", "👀"], id: \.self) { emoji in
//                            Button { print(emoji) } label: {
//                                Text(emoji).font(.system(size: 22))
//                            }
//                            .buttonStyle(.plain)
//                        }
//                        
//                        Button { print("Abrir emojis") } label: {
//                            Image(systemName: "plus")
//                                .foregroundStyle(.secondary)
//                        }
//                        .buttonStyle(.plain)
//                    }
//                    .padding(.vertical, 10)
//                    .padding(.horizontal, 10)
//                    .background(
//                        Capsule()
//                            .foregroundStyle(.accent.opacity(0.2))
//                            .shadow(radius: 2)
//                    )
//                    
//                    Spacer()
//                    
//                    Button {
//                        print("abrir chat")
//                    } label: {
//                        Image(systemName: "message")
//                            .foregroundStyle(.white)
//                    }
//                    .padding(.vertical, 10)
//                    .padding(.horizontal, 15)
//                    .background(
//                        Capsule()
//                            .foregroundStyle(.accent.opacity(0.5))
//                            .shadow(radius: 2)
//                    )
//                }
//            }
//        }
//    }
//    
//    private func saveComment(_ text: String) {
//        userRepository.updateComment(for: item as! InterestItem, newComment: text) { success in
//            if success {
//                item.comment = text
//                editingComment = false
//            }
//        }
//    }
//}

private extension FooterMediaView {
    func openOrCreateChat() {
        
        targetChat = chatService.chats.first(where: { $0.userIds.contains(ownerID) })
        navigateToChat = true
    }
    
    func emojiDescription(_ emoji: String) -> String {
        switch emoji {
        case "🪩": return "Disco ball"
        case "🤩": return "Star eyes"
        case "😭": return "Crying face"
        case "👀": return "Eyes"
        default: return "Emoji"
        }
    }
}
