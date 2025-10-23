//
//  MatchCard.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 02/09/25.
//

import SwiftUI

struct MatchCard: View {
    var match: Match
    @StateObject var chatService = ChatService.shared
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @State private var navigateToChat = false
    @State private var targetChat: Chat?
    @StateObject var matchContext = MatchChatContext()
    @State var currentUserId: String
    @State var otherUser: User
    @State private var tappedEmoji: String?
    @EnvironmentObject private var chatListViewModel: ChatListViewModel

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
            .frame(maxWidth: .infinity, maxHeight: 190)
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.ourWhite.opacity(0.3))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(.ourWhite, lineWidth: 2)
            )
//            .padding(.horizontal, 8)
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Match card with \(friend?.name ?? "a friend")")
            .accessibilityHint("Contains shared interest, reaction options, and chat button")
            .navigationDestination(isPresented: $navigateToChat) {
                if let chat = chatListViewModel.chats.first(where: { $0.userIds.contains(otherUser.userId) }) {
                    ChatView(chat: chat, match: match)
                        .environmentObject(exploreViewModel)
                }
            }
        }
    }
    
    private var me: User? {
        match.users.first(where: { $0.recordID.recordName == currentUserId })
    }
    
    private var friend: User? {
        match.users.first(where: { $0.recordID.recordName != currentUserId })
    }
}

// MARK: - Subviews
private extension MatchCard {
    
    var header: some View {
        HStack {
            userProfileView(user: me, fallbackName: "You")
            Spacer(minLength: 0)
            
            VStack(spacing: 8) {
                if let item = match.interests.first {
                    interestView(item: item)
                        .accessibilityLabel("Shared interest: \(item.displayName ?? "Unknown")")
                        .accessibilityHint("Double tap to open details")
                }
            }
            
            Spacer(minLength: 0)
            userProfileView(user: friend, fallbackName: "Friend")
        }
    }
    
    var footer: some View {
        HStack {
            emojiBar
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityLabel("Reaction bar")
                .accessibilityHint("Double tap an emoji to send a quick reaction")
            
            Spacer(minLength: 8)
            
            chatButton
                .accessibilityLabel("Open chat")
                .accessibilityHint("Double tap to start or continue a conversation with this match")
            
            Spacer(minLength: 0)
        }
    }
    
    var emojiBar: some View {
        HStack(spacing: 15) {
            
            ForEach(["🪩", "🤩", "😭", "👀", "🥰"], id: \.self) { emoji in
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
                            if let chat = chatService.chats.first(where: { $0.userIds.contains(otherUser.userId) }) {
                                chatService.sendReplyMatch(text: tappedEmoji ?? "", to: chat, repliedToMatch: match)
                            }
                        } label: {
                            Text(emoji)
                                .font(.body)
                                .frame(maxWidth: 28, maxHeight: 28)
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
                        .sensoryFeedback(.success, trigger: tappedEmoji)
                    }
                }
                .buttonStyle(.plain)
                .frame(alignment: .center)
                .sensoryFeedback(.success, trigger: tappedEmoji)
                .accessibilityLabel("React with \(emojiDescription(emoji))")
                .accessibilityHint("Sends this emoji as a reaction")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .frame(height: 44)
        .background(
            Capsule()
                .foregroundStyle(.lightPinkButton.opacity(0.5))
        )
    }
    
    var chatButton: some View {
        Button {
            openOrCreateChat()
        } label: {
            Image("chatMessage")
                .font(.system(size: 22))
                .foregroundStyle(.newWhite)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .foregroundStyle(.pinkButton.opacity(0.25))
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
                        .frame(width: 65, height: 65)
                        .clipShape(Circle())
                } else {
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .frame(width: 65, height: 65)
                }
                
                Text(user?.recordID.recordName == currentUserId
                     ? NSLocalizedString("You", comment: "Indicates the current user")
                     : (user?.name ?? fallbackName))
                    .font(.archivo(16, weight: .medium))
                    .lineLimit(1)
                    .foregroundStyle(.secondaryText)
                
            }
        }
        .accessibilityLabel(user?.recordID.recordName == currentUserId
                            ? "Your profile"
                            : "\(user?.name ?? fallbackName)'s profile")
        .accessibilityHint("Double tap to view profile details")
    }
    
    func interestView(item: InterestItem) -> some View {
        VStack {
            GeometryReader { geometry in
                CoverView(size: 200, item: item)
                    .position(x: geometry.size.width/2, y: geometry.size.height/2)
                    .scaleEffect(geometry.size.height / 210)
            }
            .frame(width: 65, height: 65)
            
            Text(item.displayName ?? "")
                .font(.archivo(16, weight: .semiBold))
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
