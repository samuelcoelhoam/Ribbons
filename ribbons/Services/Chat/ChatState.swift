//
//  ChatState.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 22/10/25.
//

import Foundation
import Combine

class ChatState: ObservableObject {
    static let shared = ChatState()
    @Published var currentActiveChatId: String?
    private init() {}
}
