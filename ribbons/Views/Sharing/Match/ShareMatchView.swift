//
//  ShareMatchView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 16/10/25.
//

import SwiftUI
struct ShareMatchView: View {
    @EnvironmentObject var userRepository: UserRepository
    var match: Match
    @State private var style: Int = 1
    @State private var selectedSection: String = "Style 1"
    
    private let sections = ["Style 1", "Style 2"]
    
    @State var showStars = true
    @State var showPlays = true
    @State var showRibbons = true
    
    @State private var shareableImage: UIImage?
    @State private var shareURL: URL?
    @State private var showShareSheet = false
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack {
                HStack {
                    BackButton()
                        .padding(.leading, 10)
                    Spacer()
                }
                .zIndex(1)
                .padding(5)
                
                VStack(spacing: .zero) {
                    VStack(spacing: 15) {
                        // MARK: - Style Selector
                        CapsuleTab(
                            selectedSection: $selectedSection,
                            sections: sections
                        )
                        .frame(maxWidth: .infinity, maxHeight: 40)
                        
                        // MARK: - Share View
                        ZStack {
                            switch selectedSection {
                            case sections.first:
                                MatchShareStyle1(match: match, showStars: $showStars)
                            case sections.last:
                                MatchShareStyle2(match: match, showStars: $showStars, showPlays: $showPlays)
                            default:
                                EmptyView()
                            }
                        }
                        .id(style)
                        .transition(.opacity)
                        .animation(.easeInOut(duration: 0.4), value: selectedSection)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white.opacity(0.4))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(.white, lineWidth: 1)
                        )
                        .frame(maxWidth: .infinity, minHeight: 550, maxHeight: 550)
                        
                        // MARK: - Toggle Buttons
                        ZStack {
                            switch selectedSection {
                            case sections.first:
                                Button { showStars.toggle() } label: {
                                    CircleIcon(image: Image(.ribbon))
                                }
                            case sections.last:
                                HStack(spacing: 15) {
                                    Button { showPlays.toggle() } label: {
                                        CircleIcon(image: Image(systemName: "play.fill"), size: 14)
                                            .foregroundStyle(.secondaryText.opacity(0.8))

                                    }
                                    Button { showStars.toggle() } label: {
                                        CircleIcon(image: Image(systemName: "star.fill"))
                                            .foregroundStyle(.secondaryText.opacity(0.8))
                                            .font(.archivo(12, weight: .regular))
                                    }
                                }
                            default:
                                Button { showStars.toggle() } label: {
                                    CircleIcon(image: Image(.ribbon))
                                        .padding(-10)
                                }
                            }
                        }
                        
                        // MARK: - Share Button
                        Button {
                            renderImage()
                        } label: {
                            HStack(alignment: .lastTextBaseline) {
                                Image(systemName: "square.and.arrow.up")
                                    .font(.archivo(16, weight: .bold))
                                Text("Share")
                                    .font(.archivo(16, weight: .bold))
                            }
                            .foregroundStyle(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(
                                Capsule().fill(Color.accent.opacity(0.8))
                            )
                        }
                    }
                }
                .padding(.horizontal, 40)
            }
            .navigationBarBackButtonHidden()
            .background(
                Image(.backgroundMatch)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            )
            // MARK: - ShareSheet Automático
            .sheet(isPresented: $showShareSheet) {
                if let image = shareableImage {
                    ShareSheet(items: [image])
                }
            }

        }
    }
    
    // MARK: - Helpers
    
    func makeBody(style: Int) -> some View {
        Group {
            if style == 1 {
                MatchShareStyle1(match: match, showStars: $showStars)
                    .environmentObject(userRepository)
            } else {
                MatchShareStyle2(match: match, showStars: $showStars, showPlays: $showPlays)
                    .environmentObject(userRepository)
            }
        }
        .frame(width: 1080 / 3)
    }
    
    func makeShareableView(style: Int) -> some View {
        VStack {
            makeBody(style: style)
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
    
    func renderImage() {
        let currentStyle = selectedSection == "Style 1" ? 1 : 2
        let view = makeShareableView(style: currentStyle)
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
