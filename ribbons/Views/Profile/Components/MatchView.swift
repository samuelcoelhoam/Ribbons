//
//  MatchView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 16/09/25.
//

import SwiftUI
import CloudKit

struct MatchView: View {
    let user: User
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var matchService: MatchService
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    
    var filters: [MediaCategory] = [.album, .artist, .channel, .game, .book, .video]
    
    // MARK: - Estados principais
    @State private var matches: [Match] = []
    @State private var isLoading = true
    @State private var selectedCategory: MediaCategory? = nil
    
    // MARK: - Estados de navegação e sheet
    @State private var selectedMatch: Match? = nil
    @State private var navigateToChat = false
    @State private var navigateToShare = false
    @State private var shareMatch: Match? = nil
    @State private var chatToOpen: Chat? = nil
    @State private var chatMatch: Match? = nil
    
    // MARK: - Filtro
    var filteredMatches: [Match] {
        if let selectedCategory {
            return matches.filter { match in
                match.interests.contains { $0.category == selectedCategory }
            }
        } else {
            return matches
        }
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 16) {
            
            // MARK: Filter Bar
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    FilterButton(
                        label: "All",
                        isSelected: selectedCategory == nil
                    ) {
                        selectedCategory = nil
                    }
                    
                    ForEach(filters, id: \.self) { category in
                        FilterButton(
                            label: category.label,
                            isSelected: selectedCategory == category
                        ) {
                            selectedCategory = category
                        }
                    }
                }
                .padding(.horizontal)
            }
            
            // MARK: Matches Content
            Group {
                if isLoading {
                    VStack {
                        Spacer()
                        VStack(spacing: 8) {
                            ProgressView()
                            Text("Loading matches...")
                                .font(.archivo(14, weight: .regular))
                                .foregroundStyle(.secondaryText)
                        }
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                } else if filteredMatches.isEmpty {
                    VStack {
                        Spacer()
                        if let selectedCategory {
                            ContentUnavailableView {
                                Label {
                                    Text(selectedCategory.emptyTitle)
                                        .font(.archivo(15, weight: .medium))
                                        .foregroundColor(.secondaryText)
                                } icon: {
                                    Image(systemName: selectedCategory.emptyIcon)
                                        .foregroundColor(.secondaryText)
                                }
                            } description: {
                                Text(selectedCategory.emptyDescription)
                                    .foregroundColor(.secondaryText.opacity(0.8))
                            }
                            .padding()
                        } else {
                            ContentUnavailableView {
                                Label("No matches yet", systemImage: "person.2.slash")
                                    .foregroundColor(.secondaryText)
                            } description: {
                                Text("Try connecting with more users who share your interests.")
                                    .foregroundColor(.secondaryText.opacity(0.8))
                            }
                            .padding()
                        }
                        Spacer()
                    }
                    
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(filteredMatches) { match in
                                Button {
                                    selectedMatch = match
                                } label: {
                                    MatchCard(match: match, userRepository: userRepository)
                                        .padding(.horizontal)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.top, 4)
                    }
                    .refreshable {
                        await refreshMatches()
                    }
                    .animation(.snappy, value: selectedCategory)
                }
            }
        }
        .onAppear {
            Task {
                await loadMatches()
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
}

extension MatchView {
    
    // MARK: - Handle Reply
    private func handleReply(for match: Match) {
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedMatch = nil
        }
        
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
    
    // MARK: - Handle Share
    private func handleShare(for match: Match) {
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedMatch = nil
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            shareMatch = match
            navigateToShare = true
        }
    }
    
    // MARK: - Data Loading
    func loadMatches() async {
        isLoading = true
        
        await withCheckedContinuation { continuation in
            if user.userId == userRepository.currentUserModel?.userId {
                matchService.fetchMatchesAsModel { result in
                    switch result {
                    case .success(let records):
                        matches = records
                    case .failure(let error):
                        print("Error fetching matches: \(error)")
                        matches = []
                    }
                    isLoading = false
                    continuation.resume()
                }
            } else {
                matchService.fetchDualMatchesAsModel(friend: user) { result in
                    switch result {
                    case .success(let records):
                        matches = records
                    case .failure(let error):
                        print("Error fetching dual matches: \(error)")
                        matches = []
                    }
                    isLoading = false
                    continuation.resume()
                }
            }
        }
    }
    
    func refreshMatches() async {
        await loadMatches()
    }
}
