//
//  Chat.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 10/09/25.
//

import Foundation

struct Chat: Identifiable, Codable {
    var id: String
    var userIds: [String]
    var messages: [Message] = []
}
