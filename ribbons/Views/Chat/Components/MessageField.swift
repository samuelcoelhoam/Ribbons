//
//  MessageField.swift
//  ChatApp
//
//  Created by Stephanie Diep on 2022-01-11.
//

import SwiftUI

struct MessageField: View {
    @EnvironmentObject var chatService: ChatService
    var chat: Chat
    @State private var message = ""

    var body: some View {
        HStack {
            CustomTextField(placeholder: Text("Enter your message here"), text: $message)
                .frame(height: 40)
            
            Button {
                sendMessage()
            } label: {
                Image(systemName: "paperplane.fill")
            }
        }
        .padding()
    }
    
    private func sendMessage() {
        guard !message.isEmpty else { return }
        chatService.sendTextMessage(text: message, to: chat)
        message = ""
    }
}

struct CustomTextField: View {
    var placeholder: Text
    @Binding var text: String
    var editingChanged: (Bool)->() = { _ in }
    var commit: ()->() = { }

    var body: some View {
        ZStack(alignment: .leading) {
            // If text is empty, show the placeholder on top of the TextField
            if text.isEmpty {
                placeholder
                .opacity(0.5)
            }
            TextField("", text: $text, onEditingChanged: editingChanged, onCommit: commit)
        }
    }
}
