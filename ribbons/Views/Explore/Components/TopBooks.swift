//
//  TopAlbumsView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//


import SwiftUI
import MusicKit

struct TopBooks: View {
    @StateObject var exploreVM = ExploreViewModel()
    
    var body: some View {
        VStack(spacing: 12) {
            ForEach(exploreVM.books, id: \.title) { book in
                HardcoverBookCard(book: book)
                    .padding(.horizontal)
            }
        }
        .task {
            if exploreVM.books.isEmpty {
                exploreVM.loadBooks()
            }
        }
    }
}
