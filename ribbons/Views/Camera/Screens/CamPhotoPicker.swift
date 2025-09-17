//
//  CameraPicker.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/09/25.
//

import SwiftUI
import AVFoundation

struct CamPhotoPicker: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var chatService: ChatService
    @State private var isFlashOn = false
    @StateObject private var cameraManager = CameraManager()
    @State private var showGallery = false
    @State private var isRecording = false
    
    @Binding var newMedia: PreviewMedia?
    var onMediaCaptured: ((PreviewMedia) -> Void)?
    var onDismiss: (() -> Void)?
    var chat: Chat
    
    var body: some View {
        ZStack {
            // Câmera no fundo
            CameraBackgroundView(cameraManager: cameraManager)
                .ignoresSafeArea()
            
            // Overlay da interface
            VStack {
                HStack {
                    // Botão voltar - comportamento condicional
                    Button("Voltar") {
                        onDismiss?() // Chama o callback para decidir o comportamento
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
        .onChange(of: cameraManager.capturedImage) { _, newImage in
            guard let img = newImage else { return }
            let fixed = normalizeImage(img)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                let media = PreviewMedia(image: fixed)
                newMedia = media
                onMediaCaptured?(media)
            }
        }
        .onChange(of: cameraManager.recordedVideoURL) { _, newURL in
            guard let url = newURL else { return }
            
            DispatchQueue.global(qos: .userInitiated).async {
                var attempts = 0
                while attempts < 50 {
                    if FileManager.default.fileExists(atPath: url.path) {
                        if let attr = try? FileManager.default.attributesOfItem(atPath: url.path),
                           let size = attr[.size] as? UInt64, size > 0 {
                            break
                        }
                    }
                    attempts += 1
                    Thread.sleep(forTimeInterval: 0.1)
                }
                
                DispatchQueue.main.async {
                    let media = PreviewMedia(videoURL: url)
                    newMedia = media
                    onMediaCaptured?(media)
                }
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
