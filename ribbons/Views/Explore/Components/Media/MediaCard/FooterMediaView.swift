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
    @EnvironmentObject private var chatListViewModel: ChatListViewModel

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
        HStack {
            if !isOwner {
                HStack(alignment: .center){
                    ForEach(["🤩", "👀", "🤮"], id: \.self) { emoji in
                        GeometryReader { geo in
                            ZStack {
                                Button {
                                    let frame = geo.frame(in: .global)
                                    exploreViewModel.explode(emoji: emoji, from: frame)
                                    
                                    tappedEmoji = emoji
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            tappedEmoji = nil
                                        }
                                    }
                                    if let chat = chatService.chats.first(where: { $0.userIds.contains(ownerID) }) {
                                        chatService.sendReplyInterest(text: tappedEmoji ?? "", to: chat, repliedToInterest: item)
                                    }
                                } label: {
                                    Text(emoji).font(.system(size: 22))
                                        .background (
                                            tappedEmoji == emoji ? Circle()
                                                    .fill(Color.pinkButton.opacity(0.15))
                                                    .frame(width: 36, height: 36)
                                                    .transition(.scale)
                                                    .animation(.easeInOut(duration: 0.2), value: tappedEmoji)
                                            
                                            : nil
                                            
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .sensoryFeedback(.success, trigger: tappedEmoji)
                        
                    }
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 10)
                .frame(maxHeight: 44)
                .background(
                    Capsule()
                        .foregroundStyle(.lightPinkButton.opacity(0.5))
                )
                //            ForEach(["🤩", "👀", "🤮"], id: \.self) { emoji in
                //                Button { print(emoji) } label: {
                //                    Text(emoji).font(.system(size: 16))
                //                }
                //                .buttonStyle(.plain)
                //            }
                
                
                
                Spacer()
                    .frame(maxWidth: 10)
                
                Button {
                    openOrCreateChat()
                } label: {
                    Image("chatMessage")
                        .foregroundStyle(.newWhite.opacity(0.6))
                        .font(.system(size: 16))
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 15)
                .frame(maxHeight: 44)
                .background(
                    Capsule()
                        .foregroundStyle(.pinkButton.opacity(0.25))
                )
            }
        }
        .navigationDestination(isPresented: $navigateToChat) {
            if let chat = chatListViewModel.chats.first(where: { $0.userIds.contains(ownerID) }) {
                ChatView(chat: chat, item: item)
                    .environmentObject(exploreViewModel)
            }
        }
    }
}

private extension FooterMediaView {
    func openOrCreateChat() {
        
        targetChat = chatService.chats.first(where: { $0.userIds.contains(ownerID) })
        navigateToChat = true
    }
    
    func emojiDescription(_ emoji: String) -> String {
        switch emoji {
        case "🤩": return "Star eyes"
        case "👀": return "Eyes"
        case "🤮": return "Disgusted Expression"
        default: return "Emoji"
        }
    }
}
