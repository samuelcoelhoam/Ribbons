//
//  TitleRow.swift
//  ChatApp
//
//  Created by Stephanie Diep on 2022-01-11.
//

import SwiftUI

struct TitleRow: View {
    let image: UIImage?
    let name: String
    
    var body: some View {
        HStack(spacing: 15) {
            if let image = image {
                            Image(uiImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 50, height: 50)
                                .clipShape(Circle())
                        } else {
                            Image(systemName: "person.crop.circle.fill")
                                .resizable()
                                .foregroundColor(.gray)
                                .frame(width: 50, height: 50)
                        }

            Text(name)
                .font(.archivo(18, weight: .bold))
                .lineLimit(1)
                .foregroundStyle(.secondaryText)
                .truncationMode(.tail)

            Spacer()
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}
