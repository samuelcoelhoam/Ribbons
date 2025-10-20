//
//  InterestView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/09/25.
//

import SwiftUI
import CloudKit

struct InterestView: View {
    let user: User
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var exploreViewModel: ExploreViewModel

    @State private var interests: [InterestItem] = []
    @State private var isLoading = true
    @State private var shouldShowDelete = false
    @State private var selectedCategory: MediaCategory? = nil
    
    // Mantém o padrão do FeedSection
    @State private var showExpanded = false
    @State private var selectedItem: MediaItem? = nil
    @State private var navigateToShare = false
    @State private var shareInterest: MediaItem? = nil
    
    @State private var targetChat: Chat?
    @State private var chatInterest: MediaItem? = nil
    let chatService = ChatService.shared
    @State private var navigateToChat = false
    
    var filters: [MediaCategory] = [.album, .artist, .channel, .game, .book, .video]
    
    var filteredInterests: [InterestItem] {
        if let selectedCategory {
            return interests.filter { $0.category == selectedCategory }
        } else {
            return interests
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .center, spacing: 16) {
                
                // MARK: - Loading / Empty states
                if isLoading {
                    VStack {
                        ProgressView()
                            .padding(.top, 4)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                } else if interests.isEmpty {
                    VStack(alignment: .center) {
                        ContentUnavailableView {
                            Label {
                                Text("\(user.name ?? "this user") still doesn't have any interests :(")
                                    .font(.archivo(15, weight: .medium))
                                    .foregroundColor(.secondaryText)
                            } icon: {
                                Image(systemName: "circle.slash")
                                    .foregroundColor(.secondaryText)
                            }
                        } description: {
                            Text("Connect your platforms to share your recent interests.")
                                .foregroundColor(.secondaryText.opacity(0.8))
                        }
                    }
                    
                } else {
                    // MARK: - Filters
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            Button {
                                selectedCategory = nil
                            } label: {
                                Text("All")
                                    .font(.archivo(16, weight: .medium))
                                    .foregroundStyle(selectedCategory == nil ? Color.ourWhite : Color.gray.opacity(0.9))
                                    .padding(.horizontal, 15)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule()
                                            .fill(selectedCategory == nil ? Color.primaryText : Color.ourWhite.opacity(0.3))
                                    )
                                    .overlay(
                                        Capsule().stroke(.offWhite, lineWidth: 1.5)
                                    )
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
                    
                    // MARK: - Interests List
                    if !filteredInterests.isEmpty {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(filteredInterests, id: \.id) { item in
                                    MediaCard(item: item) { deleted in
                                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                            interests.removeAll { $0.id == deleted.id }
                                        }
                                    }
                                    .padding(.horizontal)
                                    .onTapGesture {
                                        selectedItem = item
                                        showExpanded = true
                                    }
                                }
                            }
                            .animation(.snappy, value: selectedCategory)
                        }
                        
                    } else if let selectedCategory = selectedCategory {
                        VStack {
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
                            Spacer()
                        }
                    }
                }
            }
            .onAppear {
                loadInterests()
            }
        }
        // MARK: - Sheet (abrir card expandido)
        .sheet(isPresented: .init(
            get: { selectedItem != nil },
            set: { if !$0 { selectedItem = nil } }
        )) {
            if let item = selectedItem {
                OpenMediaCard(
                    item: item,
                    selectedItem: $selectedItem,
                    interestToShare: $shareInterest,
                    navigateToShare: $navigateToShare,
                    onReply: {
                        handleReply(for: selectedItem!)
                    })
                .environmentObject(userRepository)
            } else {
                EmptyView()
            }
        }
        
        // MARK: - Navegação para compartilhamento
        .navigationDestination(isPresented: $navigateToShare) {
            if let shareInterest = shareInterest {
                ShareInterestView(interest: shareInterest)
                    .environmentObject(userRepository)
            }
        }
        .navigationDestination(isPresented: $navigateToChat) {
            if let chat = targetChat, let match = chatInterest {
                ChatView(chat: chat, item: match)
                    .environmentObject(ChatService.shared)
                    .environmentObject(exploreViewModel)
            } else {
                EmptyView()
            }
        }
    }
    
    // MARK: - Função auxiliar
    private func loadInterests() {
        isLoading = true
        userRepository.fetchInterest(of: user) { items in
            DispatchQueue.main.async {
                self.interests = items
                self.isLoading = false
            }
        }
    }
    
    private func handleReply(for item: MediaItem) {
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedItem = nil
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            
            targetChat = chatService.chats.first(where: { $0.userIds.contains(item.owner?.userId ?? " ") })
                chatInterest = item
                navigateToChat = true
            
        }
    }
}
