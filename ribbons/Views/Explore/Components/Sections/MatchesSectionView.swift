//
//  MatchesSectionView.swift
//  ribbons
//
//  Corrigido: o chat agora responde corretamente sem reabrir o sheet.
//

import SwiftUI

struct MatchesSectionView: View {
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject private var chatListViewModel: ChatListViewModel
    
    @State private var selectedMatch: Match? = nil
    @State private var navigateToChat = false
    @State private var navigateToShare = false
    @State private var shareMatch: Match? = nil
    @State private var chatToOpen: Chat? = nil
    @State private var chatMatch: Match? = nil
    
    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("Matches")
                    .font(.archivo(24, weight: .bold))
                    .foregroundStyle(.titleText)
                    .padding(.horizontal)
                
                if !exploreViewModel.matches.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(spacing: 0) {
                            ForEach(exploreViewModel.matches) { match in
                                MatchCard(match: match, userRepository: userRepository)
                                    .frame(width: UIScreen.main.bounds.width * 0.90, height: 200)
                                    .padding(5)
                                    .onTapGesture {
                                        selectedMatch = match
                                    }
                            }
                        }
                        .padding(.horizontal, 15)
                    }
                    .scrollTargetBehavior(.viewAligned)
                    .scrollBounceBehavior(.basedOnSize)
                } else {
                    EmptyMatchesView()
                }
            }
        }
        // MARK: - Expanded Sheet
        .sheet(item: $selectedMatch) { match in
            MatchCardExpanded(
                match: match,
                onReply: {
                    handleReply(for: match)
                },
                onShare: {
                    handleShare(for: match)
                }
            )
            .environmentObject(userRepository)
            .environmentObject(exploreViewModel)
            .presentationBackground(.thinMaterial)
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        // MARK: - Navigation Destinations
        .navigationDestination(isPresented: $navigateToChat) {
            if let chat = chatToOpen, let match = chatMatch {
                ChatView(chat: chat, match: match)
                    .environmentObject(ChatService.shared)
                    .environmentObject(exploreViewModel)
            } else {
                EmptyView()
            }
        }
        .navigationDestination(isPresented: $navigateToShare) {
            if let match = shareMatch {
                ShareMatchView(match: match)
                    .environmentObject(userRepository)
            } else {
                EmptyView()
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func handleReply(for match: Match) {
        // Fecha o sheet
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedMatch = nil
        }
        
        // Espera o sheet fechar antes de navegar
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            guard let currentUser = userRepository.currentUser,
                  let otherUser = match.users.first(where: {
                      $0.recordID.recordName != currentUser.recordID.recordName
                  })
            else { return }
            
            if let chat = ChatService.shared.chats.first(where: {
                $0.userIds.contains(otherUser.userId)
            }) {
                chatToOpen = chat
                chatMatch = match
                navigateToChat = true
            }
        }
    }
    
    private func handleShare(for match: Match) {
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedMatch = nil
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            shareMatch = match
            navigateToShare = true
        }
    }
}

struct EmptyMatchesView: View {
    var body: some View {
        VStack(alignment: .center) {
            Text("When someone has an affinity with you, matches will appear here")
                .font(.archivo(14, weight: .regular))
                .foregroundStyle(.terciaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 50)
                .padding(.vertical)

            NavigationLink {
                AddFriendsView()
            } label: {
                HStack {
                    Image(systemName: "person.3.fill")
                        .foregroundStyle(.primaryText)

                    Text("Add Friend")
                        .font(.archivo(16, weight: .bold))
                        .foregroundStyle(.primaryText)
                }
                .padding(.vertical, 15)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 20).fill(.white.opacity(0.3)))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white, lineWidth: 1))
            }
            .padding(.horizontal)
        }
    }
}
