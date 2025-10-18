//
//  AlbumCoverView.swift
//  kanban
//
//  Created by Jessica Rodrigues on 07/09/25.
//

import CachedAsyncImage
import SwiftUI

struct AlbumCoverView: View {
    var size: CGFloat
    var imageURL: String?
    @State private var rotate = false

    var body: some View {
        ZStack {
            ArtistCoverView(size: size*0.8, imageURL: imageURL)
                .offset(x: 25)

            if let urlString = imageURL,
               let url = URL(string: urlString) {
                CachedAsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(width: size*0.8, height: size*0.8)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: size*0.8, height:  size*0.8)
                            .clipped()
                    case .failure:
                        Image(systemName: "photo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: size*0.8, height: size*0.8)
                            .foregroundColor(.gray)
                    @unknown default:
                        EmptyView()
                    }
                }
                .offset(x: -(size*0.8/6))
            }
        }
        .padding()
        .rotationEffect(.degrees(rotate ? 360 : 0))
    }
}

#Preview {
    AlbumCoverView(
        size: 200,
        imageURL: "https://djavan.com.br/content/uploads/2018/11/oceano-1152x0-c-default.jpg"
    )
}
