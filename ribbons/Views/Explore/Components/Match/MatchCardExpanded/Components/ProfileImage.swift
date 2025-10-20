//
//  ProfileImage.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/10/25.
//

import SwiftUI

struct ProfileImage: View {
    let image: UIImage
    let size: CGFloat
    
    var body: some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFill()
            .frame(maxWidth: size, maxHeight: size)
            .clipShape(Circle())
            .padding(5)
            .background(
                Circle()
                    .fill(.ourWhite.opacity(0.4))
            )
            .overlay(
                Circle()
                    .stroke(.ourWhite, lineWidth: 1)
            )
    }
}
