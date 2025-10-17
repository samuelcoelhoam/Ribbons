//
//  ArtistCoverView.swift
//  kanban
//
//  Created by Jessica Rodrigues on 07/09/25.
//

import CachedAsyncImage
import SwiftUI

struct ArtistCoverView: View {
    var size: CGFloat
    var imageURL: String?
    @State private var rotate = false

    var body: some View {
        ZStack {
            Image(.disco)
                .resizable()
                .frame(width: size, height: size)

            if let urlString = imageURL,
               let url = URL(string: urlString) {
                CachedAsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        Color.gray.opacity(0.3)
                            .frame(width: size * 0.5, height: size * 0.5)
                            .clipShape(Circle())
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: size * 0.5, height: size * 0.5)
                            .clipShape(Circle())
                    case .failure:
                        Image(systemName: "person.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: size * 0.3, height: size * 0.3)
                            .foregroundColor(.gray)
                    @unknown default:
                        EmptyView()
                    }
                }
            }
        }
        .rotationEffect(.degrees(rotate ? 360 : 0))
    }
}

#Preview {
    ArtistCoverView(
        size: 200,
        imageURL: "https://djavan.com.br/content/uploads/2018/11/oceano-1152x0-c-default.jpg"
    )
}
