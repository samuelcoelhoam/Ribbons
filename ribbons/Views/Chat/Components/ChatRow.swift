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
    
    var body: some View {
        HStack {
            if let friend = friendInChat {
                if let image = friend.profilePic {
                    Image(uiImage: image)
                        .resizable()
                        .frame(width: 60, height: 60)
                        .clipShape(Circle())
                } else {
                    Circle().fill(.gray).frame(width: 40, height: 40)
                }
                
                Text(friend.name ?? "Sem nome")
                    .font(.body)
            } else {
                // fallback se não achou o friend no repositório
                Image(systemName: "person.crop.circle.fill")
                    .resizable()
                    .frame(width: 40, height: 40)
                Text("Unknown User")
            }
        }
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
