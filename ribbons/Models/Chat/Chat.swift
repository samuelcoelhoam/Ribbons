//
//  Chat.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 10/09/25.
//

import Foundation
import SwiftUI

protocol DisplayableItem {
    var imageURL: String? { get }
    var category: MediaCategory { get }
    var owner : User? { get }
    var service: Service? { get }
    var details : [String]? { get }
}

class Chat: Identifiable, ObservableObject, Codable {
    var id: String
    var userIds: [String]
    
    @Published var messages: [Message] = []
    
    enum CodingKeys: String, CodingKey {
        case id
        case userIds
        case messages
    }
    
    init(id: String, userIds: [String], messages: [Message] = []) {
        self.id = id
        self.userIds = userIds
        self.messages = messages
    }
    
    // Decodable
    required convenience init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let id = try container.decode(String.self, forKey: .id)
        let userIds = try container.decode([String].self, forKey: .userIds)
        let messages = try container.decode([Message].self, forKey: .messages)
        
        self.init(id: id, userIds: userIds, messages: messages)
    }
    
    // Encodable
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(userIds, forKey: .userIds)
        try container.encode(messages, forKey: .messages)
    }
}
