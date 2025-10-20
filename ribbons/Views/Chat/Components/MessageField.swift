//
//  MessageField.swift
//  ChatApp
//
//  Created by Stephanie Diep on 2022-01-11.
//

import SwiftUI
import UIKit

struct MessageField: View {
    @StateObject var chatService = ChatService.shared
    var chat: Chat
    @StateObject private var audioRecorder = AudioRecorder()
    
    @ObservedObject var viewModel: ChatViewModel
    @ObservedObject var replyViewModel: ReplyViewModel
    @State private var message = ""
    
    
    var body: some View {
        ZStack {
            
            CustomTextField(placeholder: Text("Message..."), text: $message)
                .frame(height: 50)
            HStack {
                Spacer()
                Button {
                    send()
                } label: {
                    ZStack {
                        Image(systemName: "paperplane.fill")
                            .foregroundStyle(.ourWhite)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                    }
                    .background(
                        Color.primaryText
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical)
        
    }
    private func send() {
        guard !message.isEmpty else { return }
        if replyViewModel.isReplying {
            if let replied = replyViewModel.replyingToMessage {
                viewModel.sendReply(text: message, repliedTo: replied)
            } else if let match = replyViewModel.replyingToMatch {
                viewModel.sendReplyMatch(text: message, match: match)
                print(match.id)
            } else if let item = replyViewModel.replyingToInterest {
                chatService.sendReplyInterest(text: message, to: chat, repliedToInterest: item)
            }
            replyViewModel.sendReply()
        } else {
            viewModel.sendText(message)
        }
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
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.ourWhite)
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
