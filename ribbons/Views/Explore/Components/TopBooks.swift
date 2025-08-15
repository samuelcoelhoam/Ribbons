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
        let onlyBooks = exploreVM.media.compactMap { $0 as? Book }
        VStack(spacing: 12) {
            ForEach(onlyBooks, id: \.id) { book in
                BookCard(book: book)
                    .padding(.horizontal)
            }
        }
        .task {
            exploreVM.loadBooks()
            
        }
    }
}
