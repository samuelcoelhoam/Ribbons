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
    
    @State private var showCamera = false
    @State private var showPermissionAlert = false
    @State private var selectedImageData: Data? = nil
    @State private var selectedImage: UIImage?

    var body: some View {
        HStack {
            // Botão da câmera
            
            NavigationLink(
                destination: CamPhotoPicker(chat: chat).environmentObject(chatService)
                    .navigationBarBackButtonHidden(true)
            ) {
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
    
    private func sendPhoto(_ image: UIImage) {
        chatService.sendPhotoMessage(image: image, to: chat)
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
