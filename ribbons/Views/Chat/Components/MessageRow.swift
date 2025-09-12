//
//  MessageRow.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 11/09/25.
//

import SwiftUI

struct MessageRow: View {
    let message: Message
    let currentUser: String
    
    private var isCurrentUser: Bool {
           message.senderId == currentUser
       }
    
    var body: some View {
        HStack {
            if isCurrentUser {
                Spacer() // envia para a direita
                Text(message.text)
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 15)
                            .fill(Color.blue.opacity(0.8))
                    )
                    .foregroundColor(.white)
            } else {
                Text(message.text)
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 15)
                            .fill(Color.gray.opacity(0.2))
                    )
                    .foregroundColor(.black)
                Spacer() // envia para a esquerda
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 2)
    }
}
