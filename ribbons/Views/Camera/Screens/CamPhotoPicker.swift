//
//  CameraPicker.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/09/25.
//

import SwiftUI
import AVFoundation

struct CamPhotoPicker: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var chatService: ChatService
    @State private var isFlashOn = false
    @StateObject private var cameraManager = CameraManager()
    @State private var showGallery = false
    @State private var isRecording = false
    
    @State private var previewMedia: PreviewMedia? = nil

    var chat: Chat
    
    
    var body: some View {
        ZStack {
            // Câmera no fundo
            CameraBackgroundView(cameraManager: cameraManager)
                .ignoresSafeArea()
            
            // Overlay da interface
            VStack {
                HStack {
                    // Botão voltar
                    Button("Voltar") {
                        dismiss()
                    }
                    .padding()
                    Spacer()
                    
                    // Botão flash
                    Button(isFlashOn ? "⚡️On" : "⚡️Off") {
                        isFlashOn.toggle()
                        cameraManager.isFlashOn = isFlashOn
                        cameraManager.toggleTorch(on: isFlashOn)
                    }
                    .padding()
                }
                
                Spacer()
                
                HStack {
                    // Botão galeria
                    Button("📷") {
                        showGallery = true
                    }
                    .padding()
                    Spacer()
                    Circle()
                        .strokeBorder(Color.white, lineWidth: 4)
                        .background(Circle().fill(isRecording ? Color.red : Color.white.opacity(0.2)))
                        .frame(width: 70, height: 70)
                        .onTapGesture {
                            if !isRecording {
                                cameraManager.takePhoto()
                            }
                        }
                        .simultaneousGesture(
                            LongPressGesture(minimumDuration: 0.3)
                                .onEnded { _ in
                                    isRecording = true
                                    cameraManager.startRecording()
                                }
                        )
                        .simultaneousGesture(
                            DragGesture(minimumDistance: 0)
                                .onEnded { _ in
                                    if isRecording {
                                        cameraManager.stopRecording()
                                        isRecording = false
                                    }
                                }
                        )
                    Spacer()
                    
                    // Botão trocar câmera
                    Button("🔄") {
                        cameraManager.switchCamera()
                    }
                    .padding()
                }
                .padding()
            }
        }
        .photosPicker(isPresented: $showGallery, selection: .constant(nil), matching: .images, photoLibrary: .shared())
        .onChange(of: cameraManager.capturedImage) { newImage in
            guard let img = newImage else { return }
            DispatchQueue.main.async {
                // normaliza/cria cópia para evitar problemas de orientação/alpha
                let fixed = normalizeImage(img)
                previewMedia = PreviewMedia(image: fixed)
            }
        }

        // Vídeo gravado -> aguardar arquivo estar pronto e só então setar previewMedia
        .onChange(of: cameraManager.recordedVideoURL) { newURL in
            guard let url = newURL else { return }
            // spawn background check to ensure file exists + size > 0
            DispatchQueue.global(qos: .userInitiated).async {
                var ready = false
                for _ in 0..<20 { // tenta por até ~1s (20 * 0.05)
                    if FileManager.default.fileExists(atPath: url.path) {
                        if let attr = try? FileManager.default.attributesOfItem(atPath: url.path),
                           let size = attr[.size] as? UInt64, size > 0 {
                            ready = true; break
                        }
                    }
                    Thread.sleep(forTimeInterval: 0.05)
                }
                DispatchQueue.main.async {
                    // mesmo que não tenha passado no loop, ainda apresentamos — mas preferimos quando ready == true
                    previewMedia = PreviewMedia(videoURL: url)
                }
            }
        }

        // Apresenta quando previewMedia for setado
        .fullScreenCover(item: $previewMedia) { media in
            if let img = media.image {
                MediaPreviewScreen(chat: chat, image: img, videoURL: nil)
                    .environmentObject(chatService)
            } else if let url = media.videoURL {
                MediaPreviewScreen(chat: chat, image: nil, videoURL: url)
                    .environmentObject(chatService)
            } else {
                // fallback vazio
                EmptyView()
            }
        }
    }
    private func normalizeImage(_ image: UIImage) -> UIImage {
            if image.imageOrientation == .up { return image }
            let size = image.size
            UIGraphicsBeginImageContextWithOptions(size, false, image.scale)
            image.draw(in: CGRect(origin: .zero, size: size))
            let normalized = UIGraphicsGetImageFromCurrentImageContext() ?? image
            UIGraphicsEndImageContext()
            return normalized
        }
}

struct PreviewMedia: Identifiable {
    let id = UUID()
    let image: UIImage?
    let videoURL: URL?
    init(image: UIImage) { self.image = image; self.videoURL = nil }
    init(videoURL: URL) { self.image = nil; self.videoURL = videoURL }
}
