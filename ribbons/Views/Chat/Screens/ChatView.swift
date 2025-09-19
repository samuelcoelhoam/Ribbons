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
    @State private var hasScrolledToBottom = false
    var chat: Chat
    
    private var currentUser: String {
        userRepository.currentUser?.recordID.recordName ?? ""
    }
    
    /// Retorna o amigo do chat (excluindo o currentUser)
    private var friend: User? {
        guard let currentID = userRepository.currentUser?.recordID.recordName else { return nil }
        if let friendID = chat.userIds.first(where: { $0 != currentID }) {
            return userRepository.friends.first(where: { $0.recordID.recordName == friendID })
        }
        return nil
    }
    
    var body: some View {
        VStack {
            VStack {
                if let friend = friend {
                    TitleRow(image: friend.profilePic, name: friend.name ?? "Sem nome")
                }
                ScrollViewReader { proxy in
                    ScrollView {
                        ForEach(chat.messages, id: \.id) { message in
                            
                            MessageRow(
                                message: message,
                                currentUser: currentUser
                            )
                            .id(message.id)
                        }
                        
                    }
                    .padding(.top, 10)
                    .background(.white)
                    .cornerRadius(30, corners: [.topLeft, .topRight])
                    .onTapGesture {
                        hideKeyboard()
                    }
                    .onChange(of: chat.messages.last?.id) {oldValue, id in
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
                    }
                }
            }
            .background(Color.white)
            
            MessageField(chat: chat)
                .environmentObject(chatService)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

import SwiftUI

extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                        to: nil, from: nil, for: nil)
    }
}
