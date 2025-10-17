//
//  ShareInterestViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 17/10/25.
//

import Foundation
import SwiftUI

@MainActor
final class ShareInterestViewModel: ObservableObject {
    @Published var shareableImage: UIImage?
    @Published var shareURL: URL?
    @Published var showShareSheet = false
    
    func makeBody(
        interest: MediaItem,
        showStars: Binding<Bool>,
        showPlays: Binding<Bool>,
        userRepository: UserRepository
    ) -> some View {
        Group {
            InterestShareStyle(interest: interest, showStars: showStars, showPlays: showPlays)
                .environmentObject(userRepository)
        }
        .frame(width: 1080 / 3)
        .frame(minHeight: 550)
    }
    
    func makeShareableView(
        interest: MediaItem,
        showStars: Binding<Bool>,
        showPlays: Binding<Bool>,
        userRepository: UserRepository
    ) -> some View {
        VStack {
            makeBody(interest: interest, showStars: showStars, showPlays: showPlays, userRepository: userRepository)
                .padding()
        }
        .background(
            Image(.backgroundMatch)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        )
        .cornerRadius(20)
    }
    
    func renderImage(
        interest: MediaItem,
        showStars: Binding<Bool>,
        showPlays: Binding<Bool>,
        userRepository: UserRepository
    ) {
        let view = makeShareableView(interest: interest, showStars: showStars, showPlays: showPlays, userRepository: userRepository)
        let renderer = ImageRenderer(content: view)
        renderer.scale = UIScreen.main.scale
        
        if let image = renderer.uiImage {
            shareableImage = image
            shareURL = saveImageToTemporaryURL(image: image)
            showShareSheet = true
        }
    }
    
    private func saveImageToTemporaryURL(image: UIImage) -> URL? {
        let filename = "ribbons-share-\(UUID().uuidString).png"
        let url = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(filename)
        guard let data = image.pngData() else { return nil }
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            print("Failed to write image to temp URL: \(error)")
            return nil
        }
    }
}
