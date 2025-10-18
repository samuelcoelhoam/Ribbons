//
//  ChatListViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 06/10/25.
//


import Foundation
import SwiftUI

@MainActor
final class ChatListViewModel: ObservableObject {
//    @Published private(set) var chats: [Chat] = []
    @Published var selectedFilter: ChatFilter = .all
    @Published var isSearching: Bool = false
    @Published var searchText: String = ""
    
    @ObservedObject var chatService = ChatService.shared

        var chats: [Chat] {
            chatService.chats
        }
    
    enum ChatFilter: String, CaseIterable {
        case all = "All"
        case unread = "Unread"
        
        var label: String {
            NSLocalizedString("\(rawValue)_label", comment: "")
        }
    }
    
    private let repository: ChatRepository
    private var userRepository: UserRepository = .shared
    
    init(repository: ChatRepository? = nil) {
        if let repository {
            self.repository = repository
        } else {
            self.repository = ChatService.shared
        }
        Task {
            await load()
        }
    }
    
    func load() async {
        await repository.loadChats()
        // repository has @Published in ChatService; we read directly from shared service
        // But to avoid coupling we get value from ChatService.shared:
//        if let svc = repository as? ChatService {
//            self.chats = svc.chats
//        }
    }
    
    var filteredChats: [Chat] {
        var result = chats
        switch selectedFilter {
        case .all: break
        case .unread:
            result = result.filter { repository.getUnreadMessageCount(for: $0) > 0 }
        }
        if isSearching && !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter { chat in
                if let friend = friendInChat(chat) {
                    return (friend.name ?? "").lowercased().contains(query)
                }
                return false
            }
        }
        return sortChatsByLastMessage(result)
    }
    
    private func friendInChat(_ chat: Chat) -> User? {
        guard let currentID = userRepository.currentUser?.recordID.recordName else { return nil }
        if let friendID = chat.userIds.first(where: { $0 != currentID }) {
            return userRepository.friends.first(where: { $0.recordID.recordName == friendID })
        }
        return nil
    }
    
    private func sortChatsByLastMessage(_ chats: [Chat]) -> [Chat] {
        return chats.sorted { c1, c2 in
            let d1 = repository.getLastMessage(for: c1)?.timestamp ?? Date.distantPast
            let d2 = repository.getLastMessage(for: c2)?.timestamp ?? Date.distantPast
            return d1 > d2
        }
    }
    
    // Helpers for view
    func unreadCountForFilter() -> Int {
        chats.reduce(0) { acc, chat in
            acc + repository.getUnreadMessageCount(for: chat)
        }
    }
}
