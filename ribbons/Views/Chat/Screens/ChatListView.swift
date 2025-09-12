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
    
    var body: some View {
        NavigationStack {
            Group {
                if chatService.chats.isEmpty {
                    ContentUnavailableView(
                        "No chats yet.",
                        systemImage: "bubble.left.and.bubble.right",
                        description: Text("Start a conversation with your friends!")
                    )
                } else {
                    List(chatService.chats, id: \.id) { chat in
                        NavigationLink {
                            ChatView(chat: chat)
                                .environmentObject(chatService)
                        } label: {
                            ChatRow(chat: chat)
                        }
                    }
                }
            }
            .navigationTitle("Chats")
            .onAppear {
                chatService.loadChats()
            }
        }
    }
}
