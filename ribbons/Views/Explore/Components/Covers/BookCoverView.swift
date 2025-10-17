//
//  BookCoverView.swift
//  kanban
//
//  Created by Jessica Rodrigues on 07/09/25.
//

import CachedAsyncImage
import SwiftUI

struct BookCoverView: View {
    var size: CGFloat
    var imageURL: String?
    var onLoaded: (() -> Void)? = nil
    @State private var dominantColor: Color = .gray.opacity(0.4)

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(dominantColor)
                .frame(width: size * 0.62, height: size * 0.97)
            
            Image(.bookMockPages)
                .resizable()
                .scaledToFit()
                .frame(width: size * 0.8, height: size)
                .offset(x: -8)

            if let urlString = imageURL,
               let url = URL(string: urlString) {
                CachedAsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        Color.gray.opacity(0.3)
                            .frame(width: size * 0.8, height: size)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .frame(width: size * 0.62, height: size)
                            .task {
                                let uiImage = image.asUIImage()
                                if let color = uiImage.dominantColor() {
                                    dominantColor = Color(color)
                                }
                                onLoaded?()
                            }
                    case .failure:
                        Image(systemName: "book.closed.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: size * 0.4, height: size * 0.4)
                            .foregroundColor(.gray)
                    @unknown default:
                        EmptyView()
                    }
                }
                .offset(x:-18)
                .mask {
                    RoundedRectangle(cornerRadius: 10)
                        .frame(width: size * 0.8, height: size)
                }
            }
        }
    }
    
    private var backColor: Color {
        Color.gray.opacity(0.4)
    }
}

#Preview {
    BookCoverView(
        size: 230,
        imageURL: "https://assets.hardcover.app/external_data/41528500/299508f5a4c3d4c93d708b107a45f5573e530804.jpeg"
    )
}

struct BookCoverImageView: View {
    var size: CGFloat
    var image: Image?

    var body: some View {
        ZStack {
            Image(.bookMockPages)
                .resizable()
                .scaledToFit()
                .frame(width: size * 0.8, height: size)
                .offset(x: 5)

            if let bookImage = image {
                bookImage
                    .resizable()
                    .scaledToFill()
                    .frame(width: size * 0.7, height: size)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .mask {
                        RoundedRectangle(cornerRadius: 10)
                            .frame(width: size * 0.8, height: size)
                    }
            } else {
                Image(systemName: "book.closed.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: size * 0.4, height: size * 0.4)
                    .foregroundColor(.gray)
            }
        }
    }
}

