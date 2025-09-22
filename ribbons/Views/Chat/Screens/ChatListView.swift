//
//  ChatListView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 11/09/25.
//

import SwiftUI
import CloudKit

struct ChatListView: View {
    @EnvironmentObject var chatService: ChatService
    @EnvironmentObject var userRepository: UserRepository
    @State private var showingActions = false
    @State private var selectedChat: Chat? = nil
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @State private var selectedFilter: ChatFilter = .all
    
    enum ChatFilter: String, CaseIterable {
        case all = "All"
        case unread = "Unread"
    }
    
    var filteredChats: [Chat] {
        switch selectedFilter {
        case .all:
            return chatService.chats
        case .unread:
            return chatService.chats.filter { chat in
                chatService.getUnreadMessageCount(for: chat) > 0
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                HStack {
                    Button(action: {
                        
                    }) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundColor(.secondaryText)
                            .padding(12)
                            .background(Circle().fill(Color.white))
                            .shadow(radius: 2)
                    }
                    Spacer()
                    Text("Chat")
                        .font(.archivo(17, weight: .semiBold))
                        .foregroundStyle(.terciaryText)
                    Spacer()
                    Button(action: {
                        
                    }) {
                        Image("addMoreFriends")
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundColor(.primaryText)
                            .padding(12)
                            .background(Circle().fill(Color.white))
                            .shadow(radius: 2)
                    }
                }
                .padding(.top, 18)
                .padding(.horizontal, 24)
                .padding(.bottom, 34)
                HStack  {
                    ForEach(ChatFilter.allCases, id: \.self) { filter in
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedFilter = filter
                            }
                        }) {
                            HStack(spacing: 6) {
                                Text(filter.rawValue)
                                    .font(.archivo(16, weight: .medium))
                                    .foregroundStyle(selectedFilter == filter ? .secondaryText : .terciaryText)
                                if filter == .unread {
                                    let unreadCount = chatService.chats.reduce(0) { count, chat in
                                        count + chatService.getUnreadMessageCount(for: chat)
                                    }
                                    
                                    if unreadCount > 0 {
                                        Text("\(unreadCount)")
                                            .font(.archivo(16, weight: .medium))
                                            .foregroundStyle(selectedFilter == filter ? .terciaryText : .grayLight)                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(selectedFilter == filter ? .primaryText.opacity(0.43) : Color.white)
                            .clipShape(Capsule())
                        }
                    }
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.bottom, filteredChats.isEmpty ? 0 : 48)
                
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
                        List(filteredChats, id: \.id) { chat in
                            NavigationLink {
                                ChatView(chat: chat)
                                    .environmentObject(chatService)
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
            .background(
                Image(.backgroundStandard)
                    .ignoresSafeArea()
                    .scaledToFill()
            )
        }
    }
}
