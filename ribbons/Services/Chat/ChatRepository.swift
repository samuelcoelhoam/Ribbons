//
//  ChatRepository.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 06/10/25.
//


import Foundation

@MainActor
protocol ChatRepository {
    var chatsPublisher: Published<[Chat]>.Publisher { get }
    func loadChats() async
    func sendTextMessage(text: String, to chat: Chat)
    func sendMediaMessage(media: MediaType, to chat: Chat, duration: TimeInterval?)
    func sendReplyMessage(text: String, to chat: Chat, repliedToMessage: Message)
    func sendReplyMatch(text: String, to chat: Chat, repliedToMatch: Match)
    func sendReplyInterest(text: String, to chat: Chat, repliedToInterest: MediaItem)
    func markMessageAsRead(_ message: Message, in chat: Chat)
    func markAllMessagesAsRead(in chat: Chat)
    func getLastMessage(for chat: Chat) -> Message?
    func getUnreadMessageCount(for chat: Chat) -> Int
}
