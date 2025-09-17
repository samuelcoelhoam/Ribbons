//
//  CamControlView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 16/09/25.
//

import SwiftUI

struct CamControlView: View {
    @EnvironmentObject var chatService: ChatService
    @Environment(\.presentationMode) var presentationMode
    var chat: Chat
    
    @State private var showCamera = true
    @State private var capturedMedias: [PreviewMedia] = []
    @State private var newMedia: PreviewMedia? = nil
    @State private var isFirstMediaCapture = true
    
    var body: some View {
        ZStack {
            if showCamera {
                CamPhotoPicker(
                    newMedia: $newMedia,
                    onMediaCaptured: { media in
                        capturedMedias.append(media)
                        isFirstMediaCapture = false
                        showCamera = false // Fecha a câmera e vai para a preview
                    },
                    onDismiss: {
                        if isFirstMediaCapture {
                            // Se é a primeira mídia, volta para MessageField
                            presentationMode.wrappedValue.dismiss()
                        } else {
                            // Se já tem mídias, volta para a preview
                            showCamera = false
                        }
                    },
                    chat: chat
                )
                .environmentObject(chatService)
                .transition(.opacity)
            } else {
                MediaPreviewScreen(
                    chat: chat,
                    medias: capturedMedias,
                    isFirstMedia: capturedMedias.isEmpty,
                    onAddMoreMedia: {
                        showCamera = true // Volta para a câmera
                        isFirstMediaCapture = false
                    },
                    onDismiss: {
                        presentationMode.wrappedValue.dismiss() // Volta para MessageField
                    }
                )
                .environmentObject(chatService)
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: showCamera)
        .onChange(of: newMedia) { _, media in
            if media != nil {
                newMedia = nil
            }
        }
        .navigationBarHidden(true)
    }
}
