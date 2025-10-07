//
//  ChatView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 11/09/25.
//

import SwiftUI

struct ChatView: View {
    @EnvironmentObject var chatService: ChatService
    //    @EnvironmentObject var userRepository: UserRepository
    @StateObject private var replyViewModel = ReplyViewModel()
    //    @Environment(\.dismiss) private var dismiss
    @State private var hasScrolledToBottom = false
    @ObservedObject var chat: Chat
    var match: Match?
    //    @EnvironmentObject var exploreViewModel: ExploreViewModel
    
    //    private var currentUser: String {
    //        userRepository.currentUser?.recordID.recordName ?? ""
    //    }
    @EnvironmentObject var chatManager: ChatManager
    
    
    @StateObject var viewModel: ChatViewModel
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @StateObject private var replyVM = ReplyViewModel()
    @Environment(\.dismiss) var dismiss
    
    private var currentUser: String { userRepository.currentUser?.recordID.recordName ?? "" }
    
    init(chat: Chat, match: Match? = nil) {
        self.chat = chat
        self.match = match
        _viewModel = StateObject(wrappedValue: ChatViewModel(chat: chat))
    }
    
    var body: some View {
        VStack {
            messagesSection
            messageInputArea
        }
        .background(
            Image(.backgroundStandard)
                .resizable()
                .ignoresSafeArea()
                .scaledToFill()
        )
        .navigationBarBackButtonHidden(true)
        .onAppear {
            viewModel.bindUpdates()
            viewModel.markAllAsRead()
            if let match = match {
                replyViewModel.startReplyingMatch(to: match)
            }
        }
        .onChange(of: chat.messages) {
            chatManager.currentChat = chat
        }
    }
}

// MARK: - Subviews
extension ChatView {
    
    private var messagesSection: some View {
        VStack {
            ScrollViewReader { proxy in
                ZStack (alignment: .top) {
                    ScrollView {
                        messagesList
                    }
                    .padding(.top, 10)
                    .background(Color.clear)
                    .cornerRadius(30, corners: [.topLeft, .topRight])
                   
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
                    friendHeader
                }
            }
        }
        .onTapGesture {
            hideKeyboard()
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                    .onEnded { value in
                        // Verifica se é um deslize para baixo com duração suficiente
                        if value.translation.height > 50 { // deslize para baixo de pelo menos 50 pontos
                            hideKeyboard()
                        }
                    }
                                )
        .background(
            Image(.backgroundStandard)
                .ignoresSafeArea()
                .scaledToFill()
        )
    }
    
    private var messagesList: some View {
        VStack {
            Spacer(minLength: 0)
            ForEach(chat.messages, id: \.id) { message in
                MessageRow(
                    message: message,
                    currentUser: currentUser
                )
                .id(message.id)
                .environmentObject(exploreViewModel)
                .environmentObject(replyViewModel)
                .onAppear {
                    if message.senderId != currentUser &&
                        !message.isReadBy(userId: currentUser) {
                        chatService.markMessageAsRead(message, in: chat)
                    }
                }
            }
        }
        .frame(minHeight: UIScreen.main.bounds.height)
    }
    
    @ViewBuilder
    private var friendHeader: some View {
        if let friend = friend {
            ZStack {
                HStack {
                    BackButton()
                    Spacer()
                    NavigationLink {
                        ProfileView(user: friend, profileViewModel: ProfileViewModel())
                    } label: {
                        TitleRow(image: friend.profilePic,
                                 name: friend.name ?? "Sem nome")
                        .padding(.leading, 60)
                    }
                }
                .padding(.horizontal, 20)
            }
            .background(
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .cornerRadius(20, corners: [.bottomLeft, .bottomRight])
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white, lineWidth: 1)
                            .padding(.horizontal, 1)
                    )
                    .frame(height: 135)
                    .ignoresSafeArea(.all, edges: .top)
            )
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
        }
    }
    
    private var messageInputArea: some View {
        VStack(spacing: 0) {
            if let match = match,
               replyViewModel.isReplying,
               replyViewModel.replyingToMatch != nil {
                
                MatchReplyPreviewView(
                    match: match,
                    onCancel: { replyViewModel.cancelReply() }
                )
                .transition(.slideAndFade)
                
            } else if replyViewModel.isReplying,
                      let repliedMessage = replyViewModel.replyingToMessage {
                
                ReplyPreviewView(
                    message: repliedMessage,
                    onCancel: { replyViewModel.cancelReply() }
                )
                .transition(.slideAndFade)
            }
            
            MessageField(chat: chat, replyViewModel: replyViewModel)
                .environmentObject(chatService)
                .padding(.trailing)
        }
    }
    
    private var friend: User? {
        guard let currentID = userRepository.currentUser?.recordID.recordName else { return nil }
        if let friendID = chat.userIds.first(where: { $0 != currentID }) {
            return userRepository.friends.first(where: { $0.recordID.recordName == friendID })
        }
        return nil
    }
    
    private func chatHeader(friend: User) -> some View {
        ZStack {
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(.primaryText)
                        .padding(12)
                        .background(Circle().fill(Color.white))
                        .shadow(radius: 2)
                }
                Spacer()
                TitleRow(image: friend.profilePic, name: friend.name ?? "Sem nome")
                    .padding(.leading, 60)
            }
            .padding(.horizontal, 20)
        }
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .cornerRadius(20, corners: [.bottomLeft, .bottomRight])
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white, lineWidth: 1)
                        .padding(.horizontal, 1)
                )
                .frame(height: 135)
                .ignoresSafeArea(.all, edges: .top)
        )
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
    }
    
    private var messagesList: some View {
        ScrollViewReader { proxy in
            ZStack(alignment: .top) {
                ScrollView {
                    VStack {
                        Spacer(minLength: 0)
                        ForEach(viewModel.messages, id: \.id) { message in
                            let msgVM = MessageRowViewModel()
                            MessageRow(
                                message: message,
                                currentUser: currentUser,
                                viewModel: msgVM
                            )
                            .id(message.id)
                            .environmentObject(exploreViewModel)
                            .environmentObject(replyVM)
                            .onAppear {
                                msgVM.loadMediaIfNeeded(for: message)
                                if message.senderId != currentUser && !message.isReadBy(userId: currentUser) {
                                    viewModel.markAsRead(message)
                                }
                            }
                        }
                    }
                    .frame(minHeight: UIScreen.main.bounds.height)
                }
                .padding(.top, 10)
                .background(Color.clear)
                .cornerRadius(30, corners: [.topLeft, .topRight])
                .onTapGesture { hideKeyboard() }
                .onChange(of: chat.messages.last?.id) { _, id in
                    if let id = id {
                        withAnimation { proxy.scrollTo(id, anchor: .bottom) }
                    }
                }
                .onAppear {
                    if !hasScrolledToBottom, let lastMessage = chat.messages.last {
                        proxy.scrollTo(lastMessage.id, anchor: .bottom)
                        hasScrolledToBottom = true
                    }
                }

                if let friend = friend {
                    chatHeader(friend: friend)
                }
            }
        }
    }
}

// MARK: - Helpers
extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil, from: nil, for: nil
        )
    }
}
