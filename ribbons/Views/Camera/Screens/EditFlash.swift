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
    @EnvironmentObject var flashFeedViewModel: FlashFeedViewModel
    @EnvironmentObject var userRepository: UserRepository

    @ObservedObject var media: PreviewMedia
    @Binding var canvasView: PKCanvasView
    @Binding var isEditing: Bool
    
    var onClearTapped: () -> Void
    var onUndoTapped: () -> Void
    var onSaved: () -> Void
    let background = AnyShapeStyle(Color.black.opacity(0.2))
    let background2 = AnyShapeStyle(Color.black.opacity(0.3))

    @State private var isDrawing = false
    @State private var isPosting = false

    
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
                    }                        .background(Color.clear)
                        .frame(width: UIScreen.main.bounds.width,
                               height: UIScreen.main.bounds.height)
                        .ignoresSafeArea()
                }
            }
            
            VStack {
                if !isPosting {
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
                                    isDrawing.toggle()
                                    canvasView.drawing = PKDrawing()
                                    
                                }
                            } label: {
                                ZStack {
                                    Text("Salvar")
                                        .font(.archivo(18, weight: .semiBold))
                                        .foregroundStyle(.ourWhite)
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
                                            .overlay(RoundedRectangle(cornerRadius: 24).stroke(.ourWhite.opacity(1), lineWidth: 1))
                                    }
                                }
                            }
                            .padding()
                            
                        } else {
                            Button {
                                isDrawing.toggle()
                            } label: {
                                CamCircleIcon(image: Image(.to), size: 24, frameSize: 42)
                                
                            }
                            //                        }
                            .padding()
                        }
                        
                    }
                    .padding(.top)
                } else {
                    VStack {
                        
                        
                        ProgressView(value: viewModel.uploadProgress, total: 1.0)
                            .progressViewStyle(.linear)
                            .tint(.offWhite)
                            .frame(height: 3)
                            .transition(.opacity)
                        HStack (alignment: .top) {
                            HStack {
                                
                                if let pic = userRepository.currentUserModel?.profilePic {
                                        Image(uiImage: pic)
                                            .resizable()
                                            .aspectRatio(contentMode: .fill) // mantém proporção, preenche o espaço
                                                .frame(width: 36, height: 36)
                                                .cornerRadius(110)
                                                .clipped()
                                }
                                VStack (alignment: .leading) {
                                    Text("Your Flash")
                                        .font(.archivo(14, weight: .bold))
                                        .foregroundColor(.cyanDark)
                                    Text("Posting...")
                                        .font(.archivo(12, weight: .regular))
                                        .foregroundColor(.grayLight)
                                }
                            }
                            .padding()
                            .background(RoundedRectangle(cornerRadius: 20)
                                .fill(Color.black.opacity(0.3))
                                .overlay(RoundedRectangle(cornerRadius: 20)
                                    .fill(background2)
                                    .stroke(.ourWhite.opacity(1), lineWidth: 1)
                                )
                                        )
                            .cornerRadius(20, corners: .allCorners)
                                     Spacer()
                            
                            
                            Button {
                                onSaved()
                            } label: {
                                CamCircleIcon(image: Image(.dismissPost), size: 15, frameSize: 32)
                                
                            }
                        }
                    }
                    .padding(.top, 16)
                    .padding(.horizontal)
                }
                
                Spacer()
                if !isDrawing && !isPosting {
                    Button() {
                            isPosting = true
                            if let image = media.image {
                                viewModel.saveFlash(image: image, feedViewModel: flashFeedViewModel) { success in
                                    if success {
                                        onSaved()
                                        canvasView.drawing = PKDrawing()
                                    }
                                }
                            }
                        
                    } label: {
                        
                        ZStack {
                            Circle()
                                .foregroundStyle(Color.ourWhite.opacity(0.8))
                                .frame(width: 90, height: 90)
                            Circle()
                                .fill(.thinMaterial)
                                .frame(width: 90, height: 90)
                                .overlay(Circle().stroke(.ourWhite.opacity(1), lineWidth: 1))
                            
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
