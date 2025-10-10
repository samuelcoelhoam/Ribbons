//
//  Message.swift
//  ChatApp
//
//  Created by Stephanie Diep on 2022-01-11.
//

import Foundation
enum RepliedToType: String, Codable {
    case message
    case match
}

struct Message: Identifiable, Codable, Equatable {
    var id: String
    var senderId: String
    var type: MessageType
    var text: String
    var mediaURL: String?
    var received: Bool
    var readBy: [String]
    var timestamp: Date
    var duration: Double?
    var matchUsers: [String]?
    var owner: String?
    var repliedToMessageId: String?
    var repliedToMessageText: String?
    var repliedToMessageType: MessageType?
    var repliedToMessageFont: RepliedToType?
    var matchId: String?
    
    // Propriedade computada para verificar se foi lida pelo usuário atual
        func isReadBy(userId: String) -> Bool {
            return readBy.contains(userId)
        }
        
        // Propriedade computada para verificar se foi lida por todos os participantes
        func isReadByAll(participants: [String]) -> Bool {
            let otherParticipants = participants.filter { $0 != senderId }
            return otherParticipants.allSatisfy { readBy.contains($0) }
        }
    
    // Implementação manual do Equatable para garantir comparação correta
    static func == (lhs: Message, rhs: Message) -> Bool {
        return lhs.id == rhs.id &&
        lhs.senderId == rhs.senderId &&
        lhs.type == rhs.type &&
        lhs.text == rhs.text &&
        lhs.mediaURL == rhs.mediaURL &&
        lhs.received == rhs.received &&
        lhs.readBy == rhs.readBy &&
        lhs.timestamp == rhs.timestamp &&
        lhs.duration == rhs.duration &&
        lhs.repliedToMessageId == rhs.repliedToMessageId &&
        lhs.repliedToMessageText == rhs.repliedToMessageText &&
        lhs.repliedToMessageType == rhs.repliedToMessageType &&
        lhs.matchId == rhs.matchId &&
        lhs.repliedToMessageFont == rhs.repliedToMessageFont &&
        lhs.matchUsers == rhs.matchUsers &&
        lhs.owner == rhs.owner
    }
}
