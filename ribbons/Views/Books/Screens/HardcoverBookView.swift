//
//  HardcoverBookView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 10/08/25.
//

import SwiftUI

struct HardcoverBookView: View {
    @StateObject var bookAPI = HardcoverAPIViewModel()
    
    var body: some View {
        List(bookAPI.books, id: \.title) { book in
            HardcoverBookCard(book: book)
        }
        .refreshable {
            bookAPI.fetchBooks()
        }
        .task {
            if bookAPI.books.isEmpty {
                bookAPI.fetchBooks()
            }
        }
    }
}

#Preview {
    HardcoverBookView()
}
