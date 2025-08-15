//
//  HardcoverBookView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 10/08/25.
//

import SwiftUI

struct HardcoverBookView: View {
    @StateObject var exploreVM = ExploreViewModel()
    
    var body: some View {
        let onlyBooks = exploreVM.media.compactMap { $0 as? Book }
        List(onlyBooks, id: \.title) { book in
            BookCard(book: book)
        }
        .refreshable {
            exploreVM.loadBooks()
        }
        .task {
            exploreVM.loadBooks()

        }
    }
}

#Preview {
    HardcoverBookView()
}
