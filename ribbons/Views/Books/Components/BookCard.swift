//
//  BookCard.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 09/08/25.
//

import SwiftUI

struct BookCard: View {
    
    var book: BookFromAPI
    
    var body: some View {
        HStack {
            if let url = book.imageURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(height: 150)
                            .frame(width: 100)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(height: 150)
                            .frame(width: 100)
                    case .failure:
                        Image(systemName: "book")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 150)
                            .frame(width: 100)
                    @unknown default:
                        EmptyView()
                            .frame(height: 150)
                            .frame(width: 100)
                    }
                }
                .frame(height: 150)
                .frame(width: 100)
            }
            
            VStack(alignment: .leading) {
                Text(book.title?.toTitleCase() ?? "Unkown")
                    .font(.headline)
                if let authors = book.authors {
                    Text(authors.joined(separator: ", ".toTitleCase()))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            
            Button {
                print("aqui vc adiciona ele no explore")
            } label: {
                Image(systemName: "heart.fill")
                    .frame(width: 20, height: 20)
            }
            .padding(30)

        }
    }
}
