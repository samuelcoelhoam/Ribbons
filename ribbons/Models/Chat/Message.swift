//
//  Message.swift
//  ChatApp
//
//  Created by Stephanie Diep on 2022-01-11.
//

import Foundation

struct Message: Identifiable, Codable {
    var id: String
    var senderId: String
    var type: MessageType
    var text: String
    var mediaURL: String?
    var received: Bool
    var readBy: [String]
    var timestamp: Date
    var duration: Double?
}
