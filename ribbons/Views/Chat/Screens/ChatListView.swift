//
//  ChatListView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 11/09/25.
//

import SwiftUI
import CloudKit

struct ChatListView: View {
    //    @EnvironmentObject var chatService: ChatService
    //    //    @EnvironmentObject var userRepository: UserRepository
    //    @State private var showingActions = false
    //    @State private var selectedChat: Chat? = nil
    //    //    @EnvironmentObject var exploreViewModel: ExploreViewModel
    //    @State private var selectedFilter: ChatFilter = .all
    //    @State private var isSearching = false
    //    @State private var searchText = ""
    
    
    
    @StateObject private var vm = ChatListViewModel()
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @EnvironmentObject var userRepository: UserRepository
    
    //    
    //    enum ChatFilter: String, CaseIterable {
    //        case all = "All"
    //        case unread = "Unread"
    //    }
    //    
    //    var filteredChats: [Chat] {
    //        var chats: [Chat]
    //        
    //        switch selectedFilter {
    //        case .all:
    //            chats = chatService.chats
    //        case .unread:
    //            chats = chatService.chats.filter { chat in
    //                chatService.getUnreadMessageCount(for: chat) > 0
    //            }
    //        }
    //        
    //        // Aplicar filtro de pesquisa se estiver ativo
    //        if isSearching && !searchText.isEmpty {
    //            chats = chats.filter { chat in
    //                // Buscar pelo nome do amigo no chat
    //                if let friend = getFriendInChat(chat) {
    //                    return friend.name?.lowercased().contains(searchText.lowercased()) ?? false
    //                }
    //                return false
    //            }
    //        }
    //        
    //        return sortChatsByLastMessage(chats)
    //    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack {
                    HStack {
                        if vm.isSearching {
                            // Search field expandido
                            HStack {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.secondaryText)
                                
                                TextField("Search chats...", text: $vm.searchText)
                                    .foregroundColor(.primaryText)
                                    .submitLabel(.search)
                                
                                if !vm.searchText.isEmpty {
                                    Button(action: {
                                        vm.searchText = ""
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
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    vm.isSearching = true
                                }
                            }) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 19, weight: .semibold))
                                    .foregroundColor(.secondaryText)
                                    .padding(12)
                                    .background(Circle().fill(.thickMaterial))
                                    .shadow(radius: 2)
                            }
                            
                            Spacer()
                            
                            Text("Chat")
                                .font(.archivo(17, weight: .semiBold))
                                .foregroundStyle(.terciaryText)
                                .padding(.trailing, 70)
                            
                            Spacer()
                        }
                    }
                    .padding(.top, 18)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 34)
                    
                    if !vm.isSearching {
                        
                        HStack  {
                            ForEach(ChatListViewModel.ChatFilter.allCases, id: \.self) { filter in
                                Button(action: {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        vm.selectedFilter = filter
                                    }
                                }) {
                                    HStack(spacing: 6) {
                                        Text(filter.rawValue)
                                            .font(.archivo(16, weight: .medium))
                                            .foregroundStyle(vm.selectedFilter == filter ? .secondaryText : .terciaryText)
                                        if filter == .unread {
                                            let count = vm.unreadCountForFilter()
                                            if count > 0 {
                                                Text("\(count)")
                                                    .font(.archivo(16, weight: .medium))
                                                    .foregroundStyle(vm.selectedFilter == filter ? .terciaryText : .grayLight)                                            .padding(.horizontal, 6)
                                                    .padding(.vertical, 2)
                                                    .clipShape(Capsule())
                                            }
                                                .buttonStyle(PlainButtonStyle())
                                                .padding(.horizontal, 20)
                                                .padding(.bottom, 30)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(vm.selectedFilter == filter ? .primaryText.opacity(0.43) : Color.white)
                                    .clipShape(Capsule())
                                }
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, vm.filteredChats.isEmpty ? 0 : 48)
                        if vm.filteredChats.isEmpty {
                            ContentUnavailableView(
                                vm.selectedFilter == .unread ? "No unread messages." : "No chats yet.",
                                systemImage: vm.selectedFilter == .unread ? "checkmark.circle" : "bubble.left.and.bubble.right",
                                description: Text(vm.selectedFilter == .unread ?
                                                  "You're all caught up!" :
                                                    "Start a conversation with your friends!"
                                                 )
                            )
                        } else {
                            List(vm.filteredChats, id: \.id) { chat in
                                NavigationLink {
                                    ChatView(chat: chat)
                                        .environmentObject(exploreViewModel)
                                } label: {
                                    ChatRow(chat: chat)
                                        .background(Color.clear)
                                }
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 30, trailing: 20))
                                .buttonStyle(PlainButtonStyle())
                                .labelsHidden()
                            }
                            .scrollContentBackground(.hidden)
                            .background(Color.clear)
                            .listStyle(PlainListStyle())
                        }
                        
                        
                        
                    }
                    
                }
            }
            .background(
                Image(.backgroundStandard)
                    .resizable()
                    .ignoresSafeArea()
                    .scaledToFill()
                    .onTapGesture {
                        if vm.isSearching {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                vm.isSearching = false
                                vm.searchText = ""
                                // Esconder teclado
                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                            }
                        }
                    }
            )
            .onAppear() {
                userRepository.refreshFriends()
                
                Task {
                    await vm.load()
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
