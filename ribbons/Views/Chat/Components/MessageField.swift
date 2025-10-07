//
//  MessageField.swift
//  ChatApp
//
//  Created by Stephanie Diep on 2022-01-11.
//

import SwiftUI
import UIKit

struct MessageField: View {
    //    @EnvironmentObject var chatService: ChatService
    //    @ObservedObject var chatViewModel = ChatViewModel()
    //    var chat: Chat
    //    @ObservedObject var replyViewModel: ReplyViewModel
    //    @State private var message = ""
    //    @StateObject private var audioRecorder = AudioRecorder()
    
    @ObservedObject var viewModel: ChatViewModel
    @ObservedObject var replyViewModel: ReplyViewModel
    @State private var message = ""
    
    
    var body: some View {
        HStack {
            //            NavigationLink(destination: CamControlView(chat: chat)
            //                .environmentObject(chatService)
            //                .navigationBarBackButtonHidden(true)) {
            //                    Image(systemName: "camera.fill")
            //                        .font(.system(size: 22))
            //                }
            
            CustomTextField(placeholder: Text("Enter your message here"), text: $message)
                .frame(height: 40)
                .padding(.horizontal, 20)
            
            Button {
                send()
            } label: {
                Image(systemName: "paperplane.fill")
            }
            //            .simultaneousGesture(
            //                LongPressGesture(minimumDuration: 0.2)
            //                    .onEnded { _ in
            //                        audioRecorder.startRecording()
            //                    }
            //            )
            //            .simultaneousGesture(
            //                DragGesture(minimumDistance: 0)
            //                    .onEnded { _ in
            //                        if let url = audioRecorder.stopRecording() {
            //                            sendAudioMessage(url: url)
            //                        }
            //                    }
            //            )
        }
        .padding()
        
    }
    private func send() {
        guard !message.isEmpty else { return }
        if replyViewModel.isReplying {
            if let replied = replyViewModel.replyingToMessage {
                viewModel.sendReply(text: message, repliedTo: replied)
            } else if let match = replyViewModel.replyingToMatch {
                viewModel.sendReplyMatch(text: message, match: match)
            }
            replyViewModel.sendReply()
        } else {
            viewModel.sendText(message)
        }
        message = ""
    }
    
//    private func sendTextMessage() {
//        if replyViewModel.isReplying, let repliedMessage = replyViewModel.replyingToMessage {
//            // NOVO: Enviar mensagem como resposta
//            chatService.sendReplyMessage(
//                text: message,
//                to: chat,
//                repliedToMessage: repliedMessage
//            )
//            replyViewModel.sendReply()
//        } else if replyViewModel.isReplying, let repliedMessage = replyViewModel.replyingToMatch {
//            chatService.sendReplyMatch(
//                text: message,
//                to: chat,
//                repliedToMatch: repliedMessage
//            )
//            replyViewModel.sendReply()
//            
//        } else {
//            // Mensagem normal
//            chatService.sendTextMessage(text: message, to: chat)
//        }
//        message = ""
//    }
//    private func sendAudioMessage(url: URL) {
//        if replyViewModel.isReplying, let repliedMessage = replyViewModel.replyingToMessage {
//            // NOVO: Enviar áudio como resposta
//            chatService.sendMediaReplyMessage(
//                media: .audio(url),
//                to: chat,
//                repliedToMessage: repliedMessage
//            )
//            replyViewModel.sendReply()
//        } else {
//            // Áudio normal
//            chatService.sendMediaMessage(media: .audio(url), to: chat)
//        }
//    }
}

struct CustomTextField: View {
    var placeholder: Text
    @Binding var text: String
    var editingChanged: (Bool)->() = { _ in }
    var commit: ()->() = { }
    
    var body: some View {
        ZStack(alignment: .leading) {
            // If text is empty, show the placeholder on top of the TextField
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .frame(height: 40)
            if text.isEmpty {
                placeholder
                    .opacity(0.5)
                    .padding(.horizontal, 12)
                    .padding(.vertical,20)
            }
            TextField("", text: $text, onEditingChanged: editingChanged, onCommit: commit)
                .padding(.horizontal, 12)
                .padding(.vertical,20)
            
        }
    }
}
