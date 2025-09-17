//
//  MessageField.swift
//  ChatApp
//
//  Created by Stephanie Diep on 2022-01-11.
//

import SwiftUI
import UIKit

struct MessageField: View {
    @EnvironmentObject var chatService: ChatService
    @ObservedObject var chatViewModel = ChatViewModel()
    var chat: Chat
    @State private var message = ""
    
    @State private var showCameraControl = false
    
    var body: some View {
        HStack {
            // Botão câmera com NavigationLink
            NavigationLink(destination: CamControlView(chat: chat)
                .environmentObject(chatService)
                .navigationBarBackButtonHidden(true)) {
                Image(systemName: "camera.fill")
                    .font(.system(size: 22))
            }
            
            // Campo de texto
            CustomTextField(placeholder: Text("Enter your message here"), text: $message)
                .frame(height: 40)
            
            // Botão enviar texto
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
