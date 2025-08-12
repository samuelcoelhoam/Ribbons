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
        List(exploreVM.books, id: \.title) { book in
            HardcoverBookCard(book: book)
        }
        .refreshable {
            exploreVM.loadBooks()
        }
        .task {
            if exploreVM.books.isEmpty {
                exploreVM.loadBooks()
            }
        }
    }
}

#Preview {
    HardcoverBookView()
}
