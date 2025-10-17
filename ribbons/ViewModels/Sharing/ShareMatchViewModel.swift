//
//  ShareMatchViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 17/10/25.
//

import SwiftUI

@MainActor
final class ShareMatchViewModel: ObservableObject {
    @Published var selectedSection: String = "Style 1"
    @Published var showStars = true
    @Published var showPlays = true
    @Published var showRibbons = true
    
    @Published var shareableImage: UIImage?
    @Published var shareURL: URL?
    @Published var isSharing = false
    
    var style: Int {
        selectedSection == "Style 1" ? 1 : 2
    }
    
    func makeBody(style: Int, match: Match, userRepository: UserRepository) -> some View {
        let showStarsBinding = Binding<Bool>(
            get: { self.showStars },
            set: { self.showStars = $0 }
        )
        let showPlaysBinding = Binding<Bool>(
            get: { self.showPlays },
            set: { self.showPlays = $0 }
        )
        
        return Group {
            if style == 1 {
                MatchShareStyle1(match: match, showStars: showStarsBinding)
                    .environmentObject(userRepository)
            } else {
                MatchShareStyle2(match: match, showStars: showStarsBinding, showPlays: showPlaysBinding)
                    .environmentObject(userRepository)
            }
        }
        .frame(width: 400, height: 550)
    }
    
    func makeShareableView(style: Int, match: Match, userRepository: UserRepository) -> some View {
        VStack {
            makeBody(style: style, match: match, userRepository: userRepository)
                .padding()
        }
        .background(Color.white)
        .cornerRadius(20)
    }
    
    func shareView(style: Int, match: Match, userRepository: UserRepository) async {
        let view = makeShareableView(style: style, match: match, userRepository: userRepository)
        let renderer = ImageRenderer(content: view)
        renderer.scale = UIScreen.main.scale
        
        // pequeno delay para permitir renderização completa
        try? await Task.sleep(nanoseconds: 200_000_000)
        
        guard let image = renderer.uiImage else { return }
        shareableImage = image
        
        if let url = saveImageToTemporaryURL(image: image) {
            shareURL = url
            isSharing = true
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
            print("Failed to write image to temp URL:", error)
            return nil
        }
    }
}
