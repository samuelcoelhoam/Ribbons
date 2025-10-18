//
//  MatchesSectionView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/09/25.
//

import SwiftUI

struct MatchesSectionView: View {
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject private var chatListViewModel: ChatListViewModel
    
    @State var showExpanded = false
    @State var selectedMatch: Match? = nil
    @State var navigateToChat = false
    @State var navigateToShare = false
    @State var chatMatch: Match? = nil
    @State var shareMatch: Match? = nil

    var body: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("Matches")
                    .font(.archivo(24, weight: .bold))
                    .foregroundStyle(.titleText)
                    .padding(.horizontal)
                    .accessibilityLabel("Matches Section")
                    .accessibilityHint("Here you can see your matches")
                
                if !exploreViewModel.matches.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(spacing: 0) {
                            ForEach(Array(exploreViewModel.matches.enumerated()), id: \.element.id) { index, match in
                                MatchCard(match: match, userRepository: userRepository)
                                    .frame(width: UIScreen.main.bounds.width * 0.90, height: 200)
                                    .padding(5)
                                    .onTapGesture {
                                        selectedMatch = match
                                        showExpanded = true
                                    }
                            }
                        }
                        .scrollTargetLayout()
                        .padding(.horizontal, 15)
                    }
                    .scrollTargetBehavior(.viewAligned)
                    .scrollBounceBehavior(.basedOnSize)
                } else {
                    EmptyMatchesView()
                }
            }
        }
        .sheet(item: $selectedMatch) { match in
            VStack{
                MatchCardExpanded(
                    match: match,
                    userRepository: userRepository,
                    showExpanded: $showExpanded,
                    navigateToChat: $navigateToChat,
                    navigateToShare: $navigateToShare,
                    selectedMatch: $selectedMatch,
                    matchToShare: $shareMatch
                )
            }
            .environmentObject(userRepository)
            .environmentObject(exploreViewModel)
            .presentationBackground(.thinMaterial)
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        .navigationDestination(isPresented: $navigateToChat) {
            if let match = selectedMatch,
               let otherUser = match.users.first(where: {
                   $0.recordID.recordName != userRepository.currentUser?.recordID.recordName
               }),
               let chat = ChatService.shared.chats.first(where: {
                   $0.userIds.contains(otherUser.userId)
               }) {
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
