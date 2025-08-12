//
//  BookViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 09/08/25.
//

import Foundation
import Combine

protocol BookServiceProtocol {
    func searchBooks(query: String) -> AnyPublisher<[BookFromAPI], Error>
}


@MainActor
class BooksViewModel: ObservableObject {
    private var cancellables = Set<AnyCancellable>()
    @Published var books: [Book] = []
    @Published var isbndBooks: [BookFromAPI] = []
    @Published var input: String = ""
    let bookService: BookServiceProtocol
    
    init(bookService: BookServiceProtocol) {
        self.bookService = bookService
        getInput()
    }
    
    
    private func fetchBooks(query: String) {
        bookService.searchBooks(query: query)
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: { completion in
                if case .failure(let error) = completion {
                    print("Erro ao buscar livros:", error)
                }
            }, receiveValue: { [weak self] books in
                self?.isbndBooks = books
                self?.books = self?.isbndBooks.map { Book(from: $0) } ?? []
                print("Livros carregados:", books.count)
            })
            .store(in: &cancellables)
    }
    
    func getInput() {
        $input
            .debounce(for: 0.5, scheduler: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] returnedInput in
                self?.fetchBooks(query: returnedInput)
            }
            .store(in: &cancellables)

    }
}
