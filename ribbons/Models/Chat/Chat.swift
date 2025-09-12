//
//  Chat.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 10/09/25.
//

import Foundation

protocol DisplayableItem {
    var imageURL: String? { get }
    var category: MediaCategory { get }
    var owner : User? { get }
    var service: Service? { get }
    var details : [String]? { get }
}

    struct Chat: Identifiable, Codable {
    var id: String
    var userIds: [String]
    var messages: [Message] = []
}
