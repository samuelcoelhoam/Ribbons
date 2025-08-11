//
//  HardcoverAPIViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 10/08/25.
//

import SwiftUI
import Apollo
import HardcoverAPI

class HardcoverAPIViewModel: ObservableObject {
    @Published var books : [BookQuery.Data.Me.User_book.Book] = []
    
    func fetchBooks() {
        HardcoverService.shared.apollo.fetch(query: BookQuery()) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    if let books = response.data?.me.first?.user_books.compactMap({ $0.book }) {
                        self?.books = books
                        print("Livros carregados:", books.count)
                    }
                case .failure(let error):
                    print("Fetch error:", error.localizedDescription)
                }
            }
        }
    }
}
