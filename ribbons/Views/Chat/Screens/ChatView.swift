//
//  ChatView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 11/09/25.
//


import SwiftUI
struct ChatView: View {
    @EnvironmentObject var chatService: ChatService
    @EnvironmentObject var userRepository: UserRepository
    @StateObject private var replyViewModel = ReplyViewModel()
    
    @State private var hasScrolledToBottom = false
    var chat: Chat
    
    var match: Match?
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    
    private var currentUser: String {
        userRepository.currentUser?.recordID.recordName ?? ""
    }
    @EnvironmentObject var chatManager: ChatManager
    
    var body: some View {
        VStack {
            VStack {
                if let friend = friend {
                    TitleRow(image: friend.profilePic, name: friend.name ?? "Sem nome")
                }
                
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack {
                            ForEach(chat.messages, id: \.id) { message in
                                MessageRow(
                                    message: message,
                                    currentUser: currentUser,
                                    replyViewModel: replyViewModel
                                )
                                .id(message.id)
                                .environmentObject(exploreViewModel)
                                .onAppear {
                                    if message.senderId != currentUser && !message.isReadBy(userId: currentUser) {
                                        chatService.markMessageAsRead(message, in: chat)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.top, 10)
                    .background(.white)
                    .cornerRadius(30, corners: [.topLeft, .topRight])
                    .onTapGesture {
                        hideKeyboard()
                    }
                    .onChange(of: chat.messages.last?.id) { oldValue, id in
                        if let id = id {
                            withAnimation {
                                proxy.scrollTo(id, anchor: .bottom)
                            }
                        }
                    }
                    .onAppear {
                        if !hasScrolledToBottom, let lastMessage = chat.messages.last {
                            proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            hasScrolledToBottom = true
                        }
                        chatService.markAllMessagesAsRead(in: chat)
                    }
                }
            }
            .background(Color.white)
            
            if let match = match, replyViewModel.isReplying {
                MatchReplyPreviewView(
                    match: match,
                    onCancel: {
                        replyViewModel.cancelReply()
                    }
                )
                .transition(.slideAndFade)
            } else if replyViewModel.isReplying, let repliedMessage = replyViewModel.replyingToMessage {
                ReplyPreviewView(
                    message: repliedMessage,
                    onCancel: { replyViewModel.cancelReply() }
                )
                .transition(.slideAndFade)
            }
            
            MessageField(chat: chat, replyViewModel: replyViewModel)
                .environmentObject(chatService)
        }
        .onAppear {
            chatManager.currentChat = chat
            
            if match != nil {
                replyViewModel.startReplyingMatch(to: match!)
            }
        }
        .onChange(of: chat.messages) {
            chatManager.currentChat = chat
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var friend: User? {
        guard let currentID = userRepository.currentUser?.recordID.recordName else { return nil }
        if let friendID = chat.userIds.first(where: { $0 != currentID }) {
            return userRepository.friends.first(where: { $0.recordID.recordName == friendID })
        }
        return nil
    }
}

import SwiftUI

extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                        to: nil, from: nil, for: nil)
    }
}

