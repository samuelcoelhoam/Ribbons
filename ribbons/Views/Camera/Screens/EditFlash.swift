//
//  EditFlash.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/10/25.
//

import SwiftUI
import AVKit
import PencilKit

struct EditFlashView: View {
    @StateObject private var viewModel = EditFlashViewModel()

    @ObservedObject var media: PreviewMedia
    @Binding var canvasView: PKCanvasView
    @Binding var isEditing: Bool
    
    var onClearTapped: () -> Void
    var onUndoTapped: () -> Void
    var onSaved: () -> Void
    let background = AnyShapeStyle(Color.black.opacity(0.2))
    
    @State private var isDrawing = false
    
    var body: some View {
        ZStack {
            if media.isVideo, let url = media.videoURL {
                VideoPlayer(player: AVPlayer(url: url))
                    .scaledToFill()
                    .frame(width: UIScreen.main.bounds.width,
                           height: UIScreen.main.bounds.height)
                    .clipped()
                    .ignoresSafeArea()
            } else if let image = media.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: UIScreen.main.bounds.width,
                           height: UIScreen.main.bounds.height)
                    .clipped()
                    .ignoresSafeArea()
            }
            
            if isDrawing {
                ZStack(alignment: .topTrailing) {
                    PencilCanvasView(
                        canvasView: $canvasView,
                        isDrawing: isDrawing
                    ) {
                        //                        if let baseImage = media.image {
                        //                            let merged = baseImage.mergeWith(drawing: canvasView.drawing, size: baseImage.size)
                        //                            media.image = merged
                        //                        }
                    }                        .background(Color.clear)
                        .frame(width: UIScreen.main.bounds.width,
                               height: UIScreen.main.bounds.height)
                        .ignoresSafeArea()
                    //                    VStack {
                    //                        Button("Limpar", action: onClearTapped)
                    //                        Button("Recuperar", action: onUndoTapped)
                    //                    }
                }
            }
            
            VStack {
                HStack {
                    Button {
                        if isDrawing {
                            onClearTapped()
                            isDrawing.toggle()
                        } else {
                            isEditing.toggle()
                        }
                    } label: {
                        CamCircleIcon(image: Image(.backButton), size: 18, frameSize: 42)
                    }
                    .padding()
                    
                    Spacer()
                    
                    // Botão flash
                    if isDrawing {
                        Button {
                            if let image = media.image {
                                let merged = image.mergeWith(
                                    drawing: canvasView.drawing,
                                    canvasSize: canvasView.bounds.size
                                )
                                
                                media.image = merged
                                onSaved()
                                isDrawing.toggle()
                                canvasView.drawing = PKDrawing()
                                
                            }
                        } label: {
                            ZStack {
                                Text("Salvar")
                                    .font(.archivo(18, weight: .semiBold))
                                    .foregroundStyle(.white)
                                    .padding(.vertical, 10)
                                
                                    .padding(.horizontal, 14)
                                    .accessibilityLabel("Timer Count")
                                    .accessibilityHint("Here you can find the actual duration of your video")
                            }
                            .background {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 24)
                                        .foregroundStyle(Color.cyanCam.opacity(0.8))
                                    RoundedRectangle(cornerRadius: 24)
                                        .foregroundStyle(background)
                                        .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(1), lineWidth: 1))
                                }
                            }
                        }
                        .padding()
                        
                    } else {
                        //                        HStack (spacing: 8) {
                        //                            Button {
                        //                                //                            isFlashOn.toggle()
                        //                                //                            cameraManager.isFlashOn = isFlashOn
                        //                            } label: {
                        //                                CamCircleIcon(image: Image(.toCut), size: 24, frameSize: 42)
                        //
                        //                            }
                        Button {
                            //                            isFlashOn.toggle()
                            //                            cameraManager.isFlashOn = isFlashOn
                            isDrawing.toggle()
                        } label: {
                            CamCircleIcon(image: Image(.to), size: 24, frameSize: 42)
                            
                        }
                        //                        }
                        .padding()
                    }
                    
                }
                .padding(.top)
                Spacer()
                if !isDrawing {
                    Button() {
                        if let image = media.image {
                            viewModel.saveFlash(image: image) { success in
                                if success {
                                    onSaved()
                                    canvasView.drawing = PKDrawing()
                                    if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                                                       let window = windowScene.windows.first {
                                                        // Encontra a NavigationController raiz e volta para a ExploreView
                                                        if let navigationController = window.rootViewController as? UINavigationController {
                                                            navigationController.popToRootViewController(animated: true)
                                                        }
                                                    }
                                }
                            }
                        }
                    } label: {
                        
                        ZStack {
                            Circle()
                                .foregroundStyle(Color.white.opacity(0.8))
                                .frame(width: 90, height: 90)
                            Circle()
                                .fill(.thinMaterial)
                                .frame(width: 90, height: 90)
                                .overlay(Circle().stroke(.white.opacity(1), lineWidth: 1))
                            
                            Image(.sendIcon)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 50, height: 45)
                                .padding(.top, 8)
                                .padding(.trailing, 8)
                        }
                        .padding()
                        .padding(.bottom)
                    }
                }
            }
            .padding(.vertical)
            .safeAreaInset(edge: .top) { Color.clear.frame(height: 0) }
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 0) }
            
            if viewModel.isSaving {
                            ProgressView("Salvando Flash...")
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .padding()
                                .background(.ultraThinMaterial)
                                .cornerRadius(12)
                        }
        }
        .navigationBarBackButtonHidden(true)
        .alert("Erro", isPresented: .constant(viewModel.errorMessage != nil)) {
                    Button("OK") { viewModel.errorMessage = nil }
                } message: {
                    Text(viewModel.errorMessage ?? "")
                }
    }
}

public extension UIImage {
    func mergeWith(drawing: PKDrawing, canvasSize: CGSize) -> UIImage {
        let screenSize = canvasSize
        let imageSize = self.size
        
        let imageAspect = imageSize.width / imageSize.height
        let screenAspect = screenSize.width / screenSize.height
        
        var drawRect = CGRect.zero
        
        if imageAspect > screenAspect {
            let scaledWidth = screenSize.height * imageAspect
            let xOffset = (screenSize.width - scaledWidth) / 2
            drawRect = CGRect(x: xOffset, y: 0, width: scaledWidth, height: screenSize.height)
        } else {
            let scaledHeight = screenSize.width / imageAspect
            let yOffset = (screenSize.height - scaledHeight) / 2
            drawRect = CGRect(x: 0, y: yOffset, width: screenSize.width, height: scaledHeight)
        }
        
        let scaleX = imageSize.width / drawRect.width
        let scaleY = imageSize.height / drawRect.height
        
        var transform = CGAffineTransform.identity
        transform = transform.scaledBy(x: scaleX, y: scaleY)
        transform = transform.translatedBy(x: -drawRect.origin.x, y: -drawRect.origin.y)
        
        let scaledDrawing = drawing.transformed(using: transform)
        
        UIGraphicsBeginImageContextWithOptions(imageSize, false, self.scale)
        self.draw(in: CGRect(origin: .zero, size: imageSize))
        
        let drawingImage = scaledDrawing.image(
            from: CGRect(origin: .zero, size: imageSize),
            scale: self.scale
        )
        drawingImage.draw(in: CGRect(origin: .zero, size: imageSize))
        
        let mergedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return mergedImage ?? self
    }
}
