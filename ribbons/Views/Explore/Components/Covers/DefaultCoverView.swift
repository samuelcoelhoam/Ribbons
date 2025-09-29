//
//  DefaultCoverView.swift
//  kanban
//
//  Created by Jessica Rodrigues on 07/09/25.
//

import SwiftUI


struct DefaultCoverView: View {
    var size: CGFloat
    var imageURL: String?
    var service: MediaCategory?
    private var height: CGFloat
    
    // MARK: - Init
    init(size: CGFloat, imageURL: String? = nil, service: MediaCategory? = nil) {
        self.size = size
        self.imageURL = imageURL
        self.service = service
        // Se for Steam, altura = metade da largura, senão quadrado
        self.height = (service == .game) ? size / 2 : size
    }
    
    
    var body: some View {
        if let urlString = imageURL,
           let url = URL(string: urlString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    Color.gray.opacity(0.3)
                        .frame(width: size, height: size)
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: size, height: height)
                case .failure:
                    Image(systemName: "photo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: size, height: size)
                        .foregroundColor(.gray)
                @unknown default:
                    EmptyView()
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
        } else {
            Color.gray.opacity(0.3)
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: 20))
        }
    }
}

#Preview {
    DefaultCoverView(
        size: 230,
        imageURL: "https://assets.hardcover.app/external_data/41528500/299508f5a4c3d4c93d708b107a45f5573e530804.jpeg"
    )
}
