//
//  DefaultCoverView.swift
//  kanban
//
//  Created by Jessica Rodrigues on 07/09/25.
//

import CachedAsyncImage
import SwiftUI

struct DefaultCoverView: View {
    var size: CGFloat
    var imageURL: String?
    var service: MediaCategory?
    var expanded: Bool
    
    private var height: CGFloat {
        if expanded {
            switch service {
            case .video:
                return size * 9 / 16
            default:
                return size
            }
        } else {
            return size
        }
    }
    
    private var cornerRadius: CGFloat {
        if service == .game {
            return 20
        } else {
            return expanded ? 20 : 40
        }
    }
    
    private var scaleMode: ContentMode {
        if service == .game {
            return .fit
        } else {
            return .fill
        }
    }
    
    private var scaleMode: ContentMode {
        if service == .game {
            return .fit
        } else {
            return .fill
        }
    }
    
    var body: some View {
        if let urlString = imageURL,
           let url = URL(string: urlString) {
            CachedAsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    Color.gray.opacity(0.3)
                        .frame(width: size, height: height)
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: scaleMode)
                        .frame(width: size, height: height)
                        .clipped()
                case .failure:
                    Image(systemName: "photo")
                        .resizable()
                        .aspectRatio(contentMode: scaleMode)
                        .frame(width: size, height: height)
                        .foregroundColor(.gray)
                @unknown default:
                    EmptyView()
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        } else {
            Color.gray.opacity(0.3)
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: 20))
        }
    }
}
