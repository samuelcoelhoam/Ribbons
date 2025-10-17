//
//  ShareMatchViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 17/10/25.
//
import SwiftUI

@MainActor
final class ShareMatchViewModel: ObservableObject {
    @Published var shareableImage: UIImage?
    @Published var shareURL: URL?
    @Published var showShareSheet = false
    
    func makeBody(
        style: Int,
        match: Match,
        showStars: Binding<Bool>,
        showPlays: Binding<Bool>,
        userRepository: UserRepository
    ) -> some View {
        Group {
            if style == 1 {
                MatchShareStyle1(match: match, showStars: showStars)
                    .environmentObject(userRepository)
            } else {
                MatchShareStyle2(match: match, showStars: showStars, showPlays: showPlays)
                    .environmentObject(userRepository)
            }
        }
        .frame(width: 1080 / 3)
    }
    
    func makeShareableView(
        style: Int,
        match: Match,
        showStars: Binding<Bool>,
        showPlays: Binding<Bool>,
        userRepository: UserRepository
    ) -> some View {
        VStack {
            makeBody(style: style, match: match, showStars: showStars, showPlays: showPlays, userRepository: userRepository)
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
        style: Int,
        match: Match,
        showStars: Binding<Bool>,
        showPlays: Binding<Bool>,
        userRepository: UserRepository
    ) {
        let view = makeShareableView(style: style, match: match, showStars: showStars, showPlays: showPlays, userRepository: userRepository)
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
