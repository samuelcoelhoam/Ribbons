//
//  ChatRow.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 11/09/25.
//

import SwiftUI

struct ChatRow: View {
    let chat: Chat
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var chatService: ChatService
    
    private var lastMessage: Message? {
        chatService.getLastMessage(for: chat)
    }
    
    private var unreadCount: Int {
        chatService.getUnreadMessageCount(for: chat)
    }
    
    var body: some View {
        HStack {
            if let friend = friendInChat {
                if let image = friend.profilePic {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 60, height: 60)
                        .clipShape(Circle())
                } else {
                    Circle().fill(.gray).frame(width: 60, height: 60)
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    Text(friend.name ?? "Sem nome")
                        .font(.archivo(18, weight: .bold))
                        .foregroundStyle(.secondaryText)

                    if let lastMessage = lastMessage {
                        if lastMessage.type != .text {
                            Text(lastMessage.type.rawValue)
                                .font(.archivo(14, weight: .medium))
                                .foregroundStyle(.terciaryText)
                        } else {
                            Text(lastMessage.text.prefix(30) + (lastMessage.text.count > 30 ? "..." : ""))
                                .font(.archivo(14, weight: .medium))
                                .foregroundStyle(.terciaryText)
                        }
                    } else {
                        Text("Send a message")
                            .font(.archivo(14, weight: .medium))
                            .foregroundStyle(.terciaryText)
                    }
                }
                
                Spacer()
                
                if unreadCount > 0 {
                    Text("\(unreadCount)")
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(8)
                        .background(Color.primaryText)
                        .clipShape(Circle())
                }
            } else {
                // fallback se não achou o friend no repositório
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .frame(width: 40, height: 40)
                Text("Unknown User")
            }
        }
        .background(Color.clear)
        .listRowBackground(Color.clear)
    }
    
    /// Retorna o amigo do chat (excluindo o currentUser)
    private var friendInChat: User? {
        guard let currentID = userRepository.currentUser?.recordID.recordName else { return nil }
        if let friendID = chat.userIds.first(where: { $0 != currentID }) {
            return userRepository.friends.first(where: { $0.recordID.recordName == friendID })
        }
        return nil
    }
}
