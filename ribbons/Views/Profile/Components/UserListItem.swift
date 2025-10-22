//
//  UserListItem.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/10/25.
//

import SwiftUI

struct UserListItem: View {
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject private var chatListViewModel: ChatListViewModel
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    
    let user: User
    
    @State private var showingMenu = false
    @State private var showBlockConfirmation = false
    @StateObject var chatService = ChatService.shared
    @State private var navigateToChat = false
    @State private var targetChat: Chat?
    
    @State private var currentUserId: String = ""
    @State private var otherUser: User?
    
    @StateObject var profileViewModel = ProfileViewModel()
    
    @State private var isBlocking = false
    @State private var showError = false
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        HStack(spacing: 15) {
            
            if let profilePic = user.profilePic {
                Image(uiImage: profilePic)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: 50, maxHeight: 50)
                    .clipShape(Circle())
            }
            
            if let name = user.name {
                Text(name)
                    .font(.archivo(16, weight: .semiBold))
                    .foregroundStyle(.secondaryText)
            }
            
            Spacer()
            
            Menu {
                Button {
                    openOrCreateChat()
                } label: {
                    HStack(spacing: 10) {
                        Text("Go to Conversation")
                        Image(systemName: "message")
                    }
                }
                
                Button(role: .destructive) {
                    Task {
                        await blockAndDismiss(user: user)
                    }
                } label: {
                    HStack(spacing: 10) {
                        Text("Unfriend")
                        Image(systemName: "heart.slash")
                    }
                }
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundColor(.gray)
                    .padding(8)
            }
        }
        .padding(.horizontal)
        .onAppear {
            if let id = userRepository.currentUserModel?.userId {
                currentUserId = id
            }
            otherUser = user
        }
        .alert("Block \(user.name ?? "this user")?", isPresented: $showBlockConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Block", role: .destructive) {
                Task {
                    await blockAndDismiss(user: user)
                }
            }
        } message: {
            Text("This will remove them from your friends and delete all chats.")
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Something went wrong while blocking this user.")
        }
        
        .navigationDestination(isPresented: $navigateToChat) {
            if let chat = chatListViewModel.chats.first(where: { $0.userIds.contains(user.userId) }) {
                ChatView(chat: chat)
                    .environmentObject(exploreViewModel)
            }
        }
    }
    
    func openOrCreateChat() {
        guard let currentUserId = userRepository.currentUser?.recordID.recordName else { return }
        targetChat = chatService.chats.first(where: { $0.userIds.contains(user.userId) })
        navigateToChat = true
    }
    
    private func blockAndDismiss(user: User) async {
        isBlocking = true
        do {
            try await profileViewModel.blockFriendAsync(user)
            isBlocking = false
            dismiss()
        } catch {
            isBlocking = false
            showError = true
        }
    }
}
