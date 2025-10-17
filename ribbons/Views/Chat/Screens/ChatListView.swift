//
//  ChatListView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 11/09/25.
//

import SwiftUI
import CloudKit

struct ChatListView: View {
    @StateObject var chatService = ChatService.shared
    @EnvironmentObject var userRepository: UserRepository
    @State private var showingActions = false
    @State private var selectedChat: Chat? = nil
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @State private var selectedFilter: ChatFilter = .all
    @EnvironmentObject var uiState: UIState
    @State private var searchText = ""
    @FocusState private var isSearchFieldFocused: Bool
    
    enum ChatFilter: String, CaseIterable {
        case all = "All"
        case unread = "Unread"

        var label: String {
            switch self {
            case .all:
                return NSLocalizedString("chatfilter_all", comment: "All chats")
            case .unread:
                return NSLocalizedString("chatfilter_unread", comment: "Unread chats")
            }
        }
    }
    
    var filteredChats: [Chat] {
        var chats: [Chat]
        
        switch selectedFilter {
        case .all:
            chats = chatService.chats
        case .unread:
            chats = chatService.chats.filter { chat in
                chatService.getUnreadMessageCount(for: chat) > 0
            }
        }
        
        // Aplicar filtro de pesquisa se estiver ativo
        if uiState.isSearching && !searchText.isEmpty {
            chats = chats.filter { chat in
                // Buscar pelo nome do amigo no chat
                if let friend = getFriendInChat(chat) {
                    return friend.name?.lowercased().contains(searchText.lowercased()) ?? false
                }
                return false
            }
        }
        
        return sortChatsByLastMessage(chats)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                
                VStack {
                    HStack {
                        if uiState.isSearching {
                            // Search field expandido
                            HStack {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.secondaryText)
                                
                                TextField("Search chats...", text: $searchText)
                                    .foregroundColor(.primaryText)
                                    .submitLabel(.search)
                                    .focused($isSearchFieldFocused)
                                    .onAppear {
                                        if uiState.isSearching {
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                                isSearchFieldFocused = true
                                            }
                                        }
                                    }
                                
                                if !searchText.isEmpty {
                                    Button(action: {
                                        searchText = ""
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.secondaryText)
                                    }
                                }
                            }
                            .padding(10)
                            .background(.thickMaterial)
                            .cornerRadius(12)
                            .transition(.scale.combined(with: .opacity))
                            
                            
                        } else {
                            // Botão de search normal
                            Button {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    uiState.isSearching = true
                                }
                            } label: {
                                CircleIcon(image: Image(systemName: "magnifyingglass"))
                                    .font(.system(size: 24, weight: .semibold))
                                    .foregroundStyle(.secondaryText)
                                    .background(Circle().fill(.thickMaterial))
                            }
                            
                            Spacer()
                            
                            Text("Chat")
                                .font(.archivo(17, weight: .semiBold))
                                .foregroundStyle(.terciaryText)
                            
                            Spacer()
                            
                            NavigationLink {
                                AddFriendsView()
                            } label: {
                                CircleIcon(image: Image("add_friend"))
                                    .font(.system(size: 24, weight: .semibold))
                                    .foregroundStyle(.secondaryText)
                                    .background(Circle().fill(.thickMaterial))                            }
                        }
                    }
                    .padding(.top, 18)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 18)
                    
                    if !uiState.isSearching {
                        
                        HStack  {
                            ForEach(ChatFilter.allCases, id: \.self) { filter in
                                Button(action: {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        selectedFilter = filter
                                    }
                                }) {
                                    Text(filter.label)
                                        .font(.archivo(16, weight: .medium))
                                        .foregroundStyle(selectedFilter == filter ? Color.white : Color.gray.opacity(0.9))
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background(
                                            Capsule()
                                                .fill(selectedFilter == filter ? Color.primaryText : Color.white.opacity(0.3))
                                        )
                                        .overlay(
                                            Capsule().stroke(selectedFilter == filter ? Color.clear : Color.white, lineWidth: 1)
                                        )
                                }
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, filteredChats.isEmpty ? 0 : 32)
                    }
                    Group {
                        if filteredChats.isEmpty {
                            ContentUnavailableView(
                                selectedFilter == .unread ? "No unread messages." : "No chats yet.",
                                systemImage: selectedFilter == .unread ? "checkmark.circle" : "bubble.left.and.bubble.right",
                                description: Text(selectedFilter == .unread ?
                                                  "You're all caught up!" :
                                                    "Start a conversation with your friends!"
                                                 )
                            )
                        } else {
                            ScrollView {
                                LazyVStack(spacing: 0) {
                                    ForEach(filteredChats, id: \.id) { chat in
                                        NavigationLink {
                                            ChatView(chat: chat)
                                                .environmentObject(exploreViewModel)
                                        } label: {
                                            ChatRow(chat: chat)
                                                .environmentObject(chatService)
                                                .background(Color.clear)
                                                .contentShape(Rectangle())
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                        .padding(.horizontal, 20)
                                        .padding(.bottom, 30)
                                    }
                                }
                            }
                        }
                    }
                    
                }
            }
            .onTapGesture {
                UIApplication.shared.endEditing()
                uiState.isSearching = false
            }
            .background(
                Image(.backgroundStandard)
                    .resizable()
                    .ignoresSafeArea()
                    .scaledToFill()
                    .onTapGesture {
                        if uiState.isSearching {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                uiState.isSearching = false
                                searchText = ""
                                // Esconder teclado
                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                            }
                        }
                    }
            )
        }
        .onAppear() {
            userRepository.refreshFriends()
            
            Task {
                await chatService.loadChats()
            }
            
        }
        
    }
    private func getFriendInChat(_ chat: Chat) -> User? {
        guard let currentID = userRepository.currentUser?.recordID.recordName else { return nil }
        if let friendID = chat.userIds.first(where: { $0 != currentID }) {
            return userRepository.friends.first( where: { $0.recordID.recordName == friendID })
        }
        return nil
    }
    
    private func sortChatsByLastMessage(_ chats: [Chat]) -> [Chat] {
        return chats.sorted { chat1, chat2 in
            let lastMessage1 = chatService.getLastMessage(for: chat1)?.timestamp ?? Date.distantPast
            let lastMessage2 = chatService.getLastMessage(for: chat2)?.timestamp ?? Date.distantPast
            return lastMessage1 > lastMessage2
        }
    }
}
