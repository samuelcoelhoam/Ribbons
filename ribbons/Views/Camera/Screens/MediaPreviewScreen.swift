//
//  MediaPreviewScreen.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/09/25.
//


import SwiftUI
import AVKit

struct MediaPreviewScreen: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var chatService: ChatService
    var chat: Chat
    
    @State var medias: [PreviewMedia]
    @State private var selectedMedia: PreviewMedia?
    @State private var messageText = ""
    @State private var isLoading = true
    
    var isFirstMedia: Bool = false
    var onAddMoreMedia: (() -> Void)?
    var onDismiss: (() -> Void)?
    
    var body: some View {
        ZStack {
            // Tela de carregamento
            if isLoading {
                Color.black.ignoresSafeArea()
                ProgressView()
                    .scaleEffect(1.5)
                    .tint(.white)
            } else if let current = selectedMedia {
                MediaFullView(media: current)
                    .ignoresSafeArea()
            } else {
                Color.black.ignoresSafeArea()
            }
            
            // Interface overlay
            VStack {
                if !isLoading {
                    HStack {
                        Button(action: {
                            onDismiss?() // Sempre volta para MessageField
                        }) {
                            Image(systemName: "chevron.left")
                                .foregroundColor(.white)
                                .font(.system(size: 22, weight: .bold))
                                .padding()
                                .background(Color.black.opacity(0.5))
                                .clipShape(Circle())
                        }
                        
                        Spacer()
                        
                        // Botão para adicionar mais mídias
                        Button(action: {
                            onAddMoreMedia?()
                        }) {
                            Image(systemName: "plus")
                                .foregroundColor(.white)
                                .font(.system(size: 22, weight: .bold))
                                .padding()
                                .background(Color.black.opacity(0.5))
                                .clipShape(Circle())
                        }
                    }
                    .padding(.top, 40)
                    .padding(.horizontal)
                    
                    Spacer()
                    
                    // Thumbnails
                    if medias.count > 1 {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(medias) { media in
                                    MediaThumbnailView(media: media)
                                        .frame(width: 60, height: 60)
                                        .onTapGesture {
                                            selectedMedia = media
                                        }
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(selectedMedia?.id == media.id ? Color.blue : Color.clear, lineWidth: 2)
                                        )
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Input area
                    VStack {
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
                                sendMediaMessages()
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
        .onAppear {
            if isFirstMedia && medias.isEmpty {
                onAddMoreMedia?()
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                if !medias.isEmpty {
                    selectedMedia = medias.last
                }
                isLoading = false
            }
        }
        .navigationBarHidden(true)
    }
    
    private func sendMediaMessages() {
        for media in medias {
            if let img = media.image {
                chatService.sendMediaMessage(media: .photo(img), to: chat)
            } else if let url = media.videoURL {
                chatService.sendMediaMessage(media: .video(url), to: chat, duration: 15.0)
            }
        }
        onDismiss?()
    }
}
