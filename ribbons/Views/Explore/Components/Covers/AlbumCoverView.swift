//
//  AlbumCoverView.swift
//  kanban
//
//  Created by Jessica Rodrigues on 07/09/25.
//

import SwiftUI

struct AlbumCoverView: View {
    var size: CGFloat
    var imageURL: String?
    @State private var rotate = false

    var body: some View {
        ZStack {
            ArtistCoverView(size: size*0.6, imageURL: imageURL)
                .offset(x: 25)

            if let urlString = imageURL,
               let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(width: size*0.6, height: size*0.6)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: size*0.6, height:  size*0.6)
                            .clipped()
                    case .failure:
                        Image(systemName: "photo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: size*0.6, height: size*0.6)
                            .foregroundColor(.gray)
                    @unknown default:
                        EmptyView()
                    }
                }
                .offset(x: -(size*0.6/4))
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
