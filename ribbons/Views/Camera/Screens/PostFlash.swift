//
//  PostFlash.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 16/10/25.
//

import SwiftUI
import AVFoundation
import PencilKit
import PhotosUI

struct PostFlash: View {
    // MARK: - Estados compartilhados
    @State private var isEditing = false
    @State private var isFlashOn = false
    @State private var isRecording = false
    @State private var recordingDuration: TimeInterval = 0
    @State private var timer: Timer?
    @State private var showGallery = false
    @State private var capturedMedia: PreviewMedia?
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @EnvironmentObject var flashFeedViewModel: FlashFeedViewModel

    // PencilKit
    @State private var canvasView = PKCanvasView()
    @State private var previewDrawing: PKDrawing? = nil
    @State private var drawingImage: UIImage = UIImage()
    
    // Câmera
    @StateObject private var cameraManager = CameraManager()
    @Environment(\.dismiss) private var dismiss
    
    var onMediaCaptured: ((PreviewMedia) -> Void)?
    
    var body: some View {
        ZStack {
            if !isEditing {
                // MARK: - Tela de Câmera (modo captura)
                CameraBackgroundView(cameraManager: cameraManager)
                    .ignoresSafeArea()
                
                cameraOverlay
                    .onChange(of: cameraManager.capturedImage) { _, newImage in
                        guard let img = newImage else { return }
                        let fixed = normalizeImage(img)
                        let media = PreviewMedia(image: fixed)
                        capturedMedia = media
                        isEditing = true // Muda para modo edição
                    }
                    .onChange(of: cameraManager.recordedVideoURL) { _, newURL in
                        guard let url = newURL else { return }
                        let media = PreviewMedia(videoURL: url)
                        capturedMedia = media
                        isEditing = true
                    }
            } else {
                // MARK: - Tela de Edição (modo pós-captura)
                if let media = capturedMedia {
                    EditFlashView(
                        media: media,
                        canvasView: $canvasView,
                        isEditing: $isEditing,
                        onClearTapped: onClearTapped,
                        onUndoTapped: onUndoTapped,
                        onSaved: onSaved
                    )
                    .environmentObject(flashFeedViewModel)
                    .transition(.move(edge: .trailing))
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .animation(.easeInOut, value: isEditing)
    }
}

// MARK: - Câmera Overlay
private extension PostFlash {
    var cameraOverlay: some View {
        VStack {
            HStack {
                // Voltar
                if !isRecording {
                    Button { dismiss() } label: {
                        CamCircleIcon(image: Image(.backButton), size: 18, frameSize: 42)
                    }
                    .padding()
                }
                Spacer()
                
                if isRecording {
                    VideoTimer(duration: recordingDuration)
                }
                
                Spacer()
                
                // Flash
                if !isRecording {
                    Button {
                        isFlashOn.toggle()
                        cameraManager.isFlashOn = isFlashOn
                    } label: {
                        CamCircleIcon(
                            image: isFlashOn ? Image(.enableFlash) : Image(.disableFlash),
                            size: 24,
                            frameSize: 42
                        )
                    }
                    .padding()
                }
            }
            
            Spacer()
            
            HStack {
                // Galeria
                if !isRecording {
                    Button { showGallery = true } label: {
                        CamCircleIcon(image: Image(.toGallery2), size: 42, frameSize: 64)
                    }
                    .padding()
                }
                
                Spacer()
                
                // Botão principal
                ZStack {
                    Circle()
                        .stroke(Color.ourWhite, lineWidth: 8)
                        .frame(width: 90, height: 90)
                    Circle()
                        .fill(isRecording ? .red : .ourWhite)
                        .frame(width: 70, height: 70)
                }
                .onTapGesture {
                    if !isRecording {
                        cameraManager.takePhoto()
                    }
                }
                .simultaneousGesture(
                    LongPressGesture(minimumDuration: 0.3)
                        .onEnded { _ in startRecording() }
                )
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0)
                        .onEnded { _ in stopRecording() }
                )
                
                Spacer()
                
                // Trocar câmera
                if !isRecording {
                    Button { cameraManager.switchCamera() } label: {
                        CamCircleIcon(image: Image(.camSwitch2), size: 42, frameSize: 64)
                    }
                    .padding()
                }
            }
            .padding()
        }
        .photosPicker(isPresented: $showGallery, selection: $selectedPhotoItem, matching: .images)
        .onChange(of: selectedPhotoItem) { _, newItem in
            guard let item = newItem else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    let fixed = normalizeImage(image)
                    let media = PreviewMedia(image: fixed)
                    capturedMedia = media
                    isEditing = true
                }
            }
        }
    }
}

// MARK: - Métodos Auxiliares
private extension PostFlash {
    func normalizeImage(_ image: UIImage) -> UIImage {
        if image.imageOrientation == .up { return image }
        UIGraphicsBeginImageContextWithOptions(image.size, false, image.scale)
        image.draw(in: CGRect(origin: .zero, size: image.size))
        let normalized = UIGraphicsGetImageFromCurrentImageContext() ?? image
        UIGraphicsEndImageContext()
        return normalized
    }
    
    func startRecording() {
        isRecording = true
        recordingDuration = 0
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            recordingDuration += 1
        }
        cameraManager.startRecording()
    }
    
    func stopRecording() {
        isRecording = false
        timer?.invalidate()
        cameraManager.stopRecording()
    }
    
    func onClearTapped() {
        canvasView.drawing = PKDrawing()
    }
    
    func onUndoTapped() {
        guard let preview = previewDrawing else { return }
        canvasView.drawing = preview
    }
    
    func onSaved() {
        dismiss()
    }
}
