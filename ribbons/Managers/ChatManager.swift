//
//  ChatManager.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 19/09/25.
//

import Foundation


class ChatManager: ObservableObject {
    @Published var currentChat: Chat?
    
    func getMessage(by id: String) -> Message? {
        return currentChat?.messages.first { $0.id == id }
    }
}
