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
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: .zero) {
                // MARK: - Header
                HStack {
                    BackButton()
                        .padding(.horizontal, 20)
                    Spacer()
                }
                
                VStack(spacing: 20) {
                    // MARK: - Style Selector
                    CapsuleTab(
                        selectedSection: $selectedSection,
                        sections: sections
                    )
                    .frame(maxWidth: .infinity, maxHeight: 40)
                    .onChange(of: selectedSection) { newValue, _ in
                        withAnimation(.easeInOut(duration: 0.4)) {
                            style = (newValue == "Style 1") ? 1 : 2
                        }
                    }
                    
                    // MARK: - Share View
                    ZStack {
                        if style == 1 {
                            MatchShareStyle1(match: match, showStars: $showStars)
                                .transition(.asymmetric(
                                    insertion: .opacity.combined(with: .scale),
                                    removal: .opacity
                                ))
                        } else {
                            MatchShareStyle2(match: match, showStars: $showStars, showPlays: $showPlays)
                                .transition(.asymmetric(
                                    insertion: .opacity.combined(with: .scale),
                                    removal: .opacity
                                ))
                        }
                    }
                    .id(style)
                    .animation(.easeInOut(duration: 0.4), value: style)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.white.opacity(0.4))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(.white, lineWidth: 1)
                    )
                    .frame(maxWidth: .infinity, maxHeight: 550)
                    
                    // MARK: - Toggle Buttons
                    if style == 1 {
                        Button { showStars.toggle() } label: {
                            CircleIcon(image: Image(.ribbon))
                        }
                    } else {
                        HStack(spacing: 15) {
                            Button { showPlays.toggle() } label: {
                                CircleIcon(image: Image(systemName: "play.fill"))
                                    .foregroundStyle(.secondaryText)
                            }
                            Button { showStars.toggle() } label: {
                                CircleIcon(image: Image(systemName: "star.fill"))
                                    .foregroundStyle(.secondaryText)
                            }
                        }
                    }
                    
                    // MARK: - Render Button
                    Button {
                        renderImage(style: style)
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
                    
                    // MARK: - ShareLink using URL (Transferable)
                    if let image = shareableImage {
                        let swiftUIImage = Image(uiImage: image)
                        if let url = shareURL {
                            ShareLink(
                                item: url,
                                preview: SharePreview("Achievement!", image: swiftUIImage)
                            ) {
                                Text("Share via iOS Sheet")
                                    .font(.archivo(16, weight: .bold))
                                    .foregroundStyle(.white)
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(
                                        Capsule().fill(Color.accent.opacity(0.8))
                                    )
                            }
                        }
                    }
                }
                .padding(.horizontal, 40)
            }
        }
        .navigationBarBackButtonHidden()
        .background(
            Image(.backgroundMatch)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        )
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
        .frame(width: 400, height: 550)
    }
    
    func makeShareableView(style: Int) -> some View {
        VStack {
            makeBody(style: style)
                .padding()
        }
        .background(Color.white)
        .cornerRadius(20)
    }
    
    func renderImage(style: Int) {
        let view = makeShareableView(style: style)
        let renderer = ImageRenderer(content: view)
        renderer.scale = UIScreen.main.scale
        if let image = renderer.uiImage {
            shareableImage = image
            shareURL = saveImageToTemporaryURL(image: image)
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

