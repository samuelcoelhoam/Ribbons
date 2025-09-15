//
//  MediaPreviewScreen.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/09/25.
//


import SwiftUI
import AVKit

struct MediaPreviewScreen: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var chatService: ChatService
    var chat: Chat
    var image: UIImage?
    var videoURL: URL?

    @State private var messageText = ""
    @State private var player: AVPlayer? = nil

    init(chat: Chat, image: UIImage?, videoURL: URL?) {
        self.chat = chat
        self.image = image
        self.videoURL = videoURL
        if let url = videoURL {
            // inicializa o player já no init (para evitar que o VideoPlayer seja instanciado sem player)
            _player = State(initialValue: AVPlayer(url: url))
        }
    }

    var body: some View {
        ZStack {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            } else if let player = player {
                VideoPlayer(player: player)
                    .ignoresSafeArea()
                    .onAppear {
                        // garante que começa do início e toca quando pronto
                        player.seek(to: .zero)
                        player.play()
                    }
                    .onDisappear {
                        player.pause()
                    }
            } else {
                // fallback (não deveria acontecer)
                Color.black.ignoresSafeArea()
            }

            VStack {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                            .font(.system(size: 22, weight: .bold))
                            .padding()
                            .background(Color.black.opacity(0.5))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding(.top, 40)
                .padding(.leading)

                Spacer()

                VStack {
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "plus")
                                .foregroundColor(.white)
                                .font(.system(size: 22, weight: .bold))
                                .padding()
                                .background(Color.black.opacity(0.5))
                                .clipShape(Circle())
                        }
                        Spacer()
                    }
                    .padding(.leading)

                    HStack {
                        CustomTextField(
                            placeholder: Text("Adicionar mensagem"),
                            text: $messageText
                        )
                        .frame(height: 40)
                        .padding(.horizontal)
                        .background(Color.white.opacity(0.9))
                        .cornerRadius(10)

                        Button {
                            sendMediaMessage()
                        } label: {
                            Image(systemName: "paperplane.fill")
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.blue)
                                .clipShape(Circle())
                        }
                    }
                    .padding()
                }
                .background(Color.black.opacity(0.4))
            }
        }
    }

    private func sendMediaMessage() {
        if let img = image {
            chatService.sendPhotoMessage(image: img, to: chat)
        } else if let url = videoURL {
            // descomente e implemente quando tiver sendVideoMessage
            // chatService.sendVideoMessage(videoURL: url, to: chat)
        }
        dismiss()
    }
}
