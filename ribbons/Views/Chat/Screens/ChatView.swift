//
//  ChatView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 11/09/25.
//

import SwiftUI

struct ChatView: View {
    @EnvironmentObject var chatService: ChatService
    @StateObject private var replyViewModel = ReplyViewModel()
    @State private var hasScrolledToBottom = false
    @ObservedObject var chat: Chat
    var match: Match?
    var item: MediaItem?
    @EnvironmentObject var chatManager: ChatManager
    
    @StateObject private var keyboard = KeyboardResponder()
    @StateObject var viewModel: ChatViewModel
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @Environment(\.dismiss) var dismiss
    
    @StateObject private var chatState = ChatState.shared

    private var currentUser: String { userRepository.currentUser?.recordID.recordName ?? "" }
    
    init(chat: Chat, match: Match? = nil, item: MediaItem? = nil) {
        self.chat = chat
        self.match = match
        self.item = item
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
            chatState.currentActiveChatId = chat.id
            viewModel.bindUpdates()
            viewModel.markAllAsRead()
            if let match = match {
                replyViewModel.startReplyingMatch(to: match)
            }
            if let item = item {
                replyViewModel.startReplyingInterest(to: item)
            }
                    CloudKitNotificationService.shared.subscribeToChatMessages(chatId: chat.id)
                }
        .onDisappear {
            chatState.currentActiveChatId = nil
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
                .onChange(of: keyboard.keyboardHeight) {_, newHeight in
                    if newHeight > 0, let lastMessage = chat.messages.last {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            withAnimation {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
            }
            
        }
        
        .animation(.easeOut(duration: 0.25), value: keyboard.keyboardHeight)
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
                let msgVM = MessageRowViewModel()
                MessageRow(
                    message: message,
                    currentUser: currentUser,
                    viewModel: msgVM
                )
                .id(message.id)
                .environmentObject(exploreViewModel)
                .environmentObject(replyViewModel)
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
                    .overlay(
                        Rectangle()
                            .stroke(Color.ourWhite, lineWidth: 1)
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
        ZStack {
            VStack(spacing: 0) {
                if let match = match,
                   replyViewModel.isReplying,
                   replyViewModel.replyingToMatch != nil {
                    HStack {
                        Spacer()
                        MatchReplyPreviewView(
                            match: match,
                            isOwner: true,
                            onCancel: { replyViewModel.cancelReply() }
                        )
                        .transition(.slideAndFade)
                    }
                    .padding(.top, 8)
                    .padding(.horizontal, 20)
                    
                    
                } else if let item = item,
                          replyViewModel.isReplying,
                          replyViewModel.replyingToInterest != nil {
                    HStack {
                        Spacer()
                        InterestReplyPreviewView(
                            item: item,
                            isOwner: true,
                            onCancel: { replyViewModel.cancelReply() }
                        )
                        .transition(.slideAndFade)
                    }
                    .padding(.top, 8)
                    .padding(.horizontal, 20)
                } else if replyViewModel.isReplying,
                          let repliedMessage = replyViewModel.replyingToMessage {
                    
                    ReplyPreviewView(
                        message: repliedMessage,
                        onCancel: { replyViewModel.cancelReply() }
                    )
                    .transition(.slideAndFade)
                }
                
                MessageField(chat: chat, viewModel: viewModel, replyViewModel: replyViewModel)
                    .environmentObject(chatService)
            }
        }
        .background(
            ZStack{
                if replyViewModel.isReplying {
                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .cornerRadius(20, corners: [.topLeft, .topRight])
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.ourWhite, lineWidth: 1)
                                .padding(.horizontal, 1)
                        )
                        .ignoresSafeArea(.all, edges: .bottom)
                }
            }
        )
        .frame(maxWidth: .infinity)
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
                        .background(Circle().fill(Color.ourWhite))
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
                        .stroke(Color.ourWhite, lineWidth: 1)
                        .padding(.horizontal, 1)
                )
                .frame(height: 135)
                .ignoresSafeArea(.all, edges: .top)
        )
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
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
