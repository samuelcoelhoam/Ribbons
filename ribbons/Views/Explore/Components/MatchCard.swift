//
//  MatchCard.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 02/09/25.
//

import SwiftUI

import SwiftUI

struct MatchCard: View {
    var match: Match
    @EnvironmentObject var chatService: ChatService
    @EnvironmentObject var userRepository: UserRepository
    @State private var navigateToChat = false
    @State private var targetChat: Chat?
    @StateObject var matchContext = MatchChatContext()
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @State var currentUserId: String
    @State var otherUser: User
    
    
    init(match: Match, userRepository: UserRepository) {
        self.match = match
        let currentUserId = userRepository.currentUser?.recordID.recordName ?? ""
        self.currentUserId = currentUserId
        self.otherUser = match.users.first(where: { $0.recordID.recordName != currentUserId })!
    }
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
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
                
                HStack(spacing: 20) {
                    HStack(spacing: 12) {
                        ForEach(["🪩", "🤩", "😭", "👀"], id: \.self) { emoji in
                            Button(action: {
                                print(emoji)
                                chatService.sendReplyMatch(text: emoji, to: chatService.chats.first(where: { $0.userIds.contains(otherUser.userId) })!, repliedToMatch: match)
                            }, label: {
                                Text(emoji).font(.body)
                            })
                            .buttonStyle(.plain)
                        }
                        
                        Button {
                            print("Abrir emojis")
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
            }
            .padding(12)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.white.opacity(0.3))
            )
            .overlay (
                RoundedRectangle(cornerRadius: 20)
                    .stroke(.white, lineWidth: 1)
            )
            .padding(.horizontal, 20)
            .navigationDestination(isPresented: $navigateToChat) {
                
                ChatView(chat: chatService.chats.first(where: { $0.userIds.contains(otherUser.userId) })!, match: match)
                    .environmentObject(chatService)
                    .environmentObject(exploreViewModel)
                
            }
            
            
        }
    }
    private func openOrCreateChat() {
        guard let currentUserId = userRepository.currentUser?.recordID.recordName,
              let otherUser = match.users.first(where: { $0.recordID.recordName != currentUserId }) else {
            return
        }
        
        // Verificar se já existe um chat com este usuário
        targetChat = chatService.chats.first(where: { $0.userIds.contains(otherUser.userId) })
        navigateToChat = true
        
    }
}
