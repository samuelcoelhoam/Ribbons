//
//  HardcoverBookCard.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 10/08/25.
//


import SwiftUI
import HardcoverAPI

struct HardcoverBookCard: View {
    var book: BookQuery.Data.Me.User_book.Book
    
    private var authorsText: String {
        book.contributions
            .compactMap { $0.author?.name }
            .joined(separator: ", ")
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Imagem do livro
            bookCoverImage
            
            // Detalhes do livro
            bookDetails
            
            // Botão de favorito
            favoriteButton
        }
        .frame(height: 150)
        .padding(.vertical, 8)
    }
    
    @ViewBuilder
    private var bookCoverImage: some View {
        if let urlString = book.image?.url, let url = URL(string: urlString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                case .failure:
                    defaultBookImage
                @unknown default:
                    defaultBookImage
                }
            }
            .frame(width: 100, height: 150)
        } else {
            defaultBookImage
        }
    }
    
    private var defaultBookImage: some View {
        Image(systemName: "book.closed.fill")
            .resizable()
            .scaledToFit()
            .frame(width: 100, height: 150)
            .foregroundColor(.gray)
    }
    
    private var bookDetails: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(book.title ?? "Unknown Title")
                .font(.headline)
                .lineLimit(2)
            
            if !authorsText.isEmpty {
                Text(authorsText)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var favoriteButton: some View {
        Button {
            print("Book favorited: \(book.title ?? "")")
        } label: {
            Image(systemName: "heart")
                .symbolVariant(.fill)
                .foregroundColor(.pink)
                .frame(width: 44, height: 44)
        }
    }
}
