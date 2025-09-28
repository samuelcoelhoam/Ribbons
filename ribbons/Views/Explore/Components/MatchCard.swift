//
//  MatchCard.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 02/09/25.
//

import SwiftUI

struct MatchCard: View {
    var match: Match
    let chatService = ChatService.shared
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @State private var navigateToChat = false
    @State private var targetChat: Chat?
    @StateObject var matchContext = MatchChatContext()
    @State var currentUserId: String
    @State var otherUser: User
    @State private var tappedEmoji: String?
    
    init(match: Match, userRepository: UserRepository) {
        self.match = match
        let currentUserId = userRepository.currentUser?.recordID.recordName ?? ""
        self.currentUserId = currentUserId
        self.otherUser = match.users.first(where: { $0.recordID.recordName != currentUserId })!
    }
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                header
                footer
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.white.opacity(0.3))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(.white, lineWidth: 1)
            )
            .padding(.horizontal, 8)
            .navigationDestination(isPresented: $navigateToChat) {
                if let chat = chatService.chats.first(where: { $0.userIds.contains(otherUser.userId) }) {
                    ChatView(chat: chat, match: match)
                        .environmentObject(chatService)
                        .environmentObject(exploreViewModel)
                }
            }
        }
    }
}

// MARK: - Subviews
private extension MatchCard {
    
    var header: some View {
        HStack(spacing: 40) {
            userProfileView(user: match.users.first, fallbackName: "Você")
            
            VStack(spacing: 8) {
                if let item = match.interests.first {
                    interestView(item: item)
                }
            }
            
            userProfileView(user: match.users.last, fallbackName: "Amigo")
        }
    }
    
    var footer: some View {
        HStack(spacing: 20) {
            emojiBar
            chatButton
        }
    }
    
    var emojiBar: some View {
        HStack(spacing: 12) {
            ForEach(["🪩", "🤩", "😭", "👀"], id: \.self) { emoji in
                GeometryReader { geo in
                    Button {
                        let frame = geo.frame(in: .global)
                        exploreViewModel.explode(emoji: emoji, from: frame)
                        
                        tappedEmoji = emoji
                        if let chat = chatService.chats.first(where: { $0.userIds.contains(otherUser.userId) }) {
                            chatService.sendReplyMatch(text: tappedEmoji ?? "", to: chat, repliedToMatch: match)
                        }
                    } label: {
                        Text(emoji).font(.body)
                    }
                    .buttonStyle(.plain)
                    .sensoryFeedback(.success, trigger: tappedEmoji)
                }
            }
            
            Button {
                print("abrir emojis")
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
    }
    
    var chatButton: some View {
        Button {
            openOrCreateChat()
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
    
    func userProfileView(user: User?, fallbackName: String) -> some View {
        NavigationLink {
            ProfileView(user: user, profileViewModel: ProfileViewModel())
        } label: {
            VStack {
                if let profile = user?.profilePic {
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
                
                Text(user?.name ?? fallbackName)
                    .font(.archivo(14, weight: .medium))
                    .lineLimit(1)
            }
        }
    }
    
    func interestView(item: InterestItem) -> some View {
        VStack {
            GeometryReader { geometry in
                CoverView(size: 200, item: item)
                    .position(x: geometry.size.width/2, y: geometry.size.height/2)
                    .scaleEffect(geometry.size.height / 210)
            }
            .frame(width: 80, height: 80)
            
            Text(item.displayName ?? "")
                .font(.archivo(14, weight: .semiBold))
                .multilineTextAlignment(.center)
                .foregroundStyle(.accent)
                .lineLimit(2)
                .frame(width: 100)
        }
    }
}

// MARK: - Helpers
private extension MatchCard {
    func openOrCreateChat() {
        guard let currentUserId = userRepository.currentUser?.recordID.recordName,
              let otherUser = match.users.first(where: { $0.recordID.recordName != currentUserId }) else {
            return
        }
        
        targetChat = chatService.chats.first(where: { $0.userIds.contains(otherUser.userId) })
        navigateToChat = true
    }
}
