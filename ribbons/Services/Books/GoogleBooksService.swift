//
//  GoogleBooksService.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 09/08/25.
//

import Foundation
import Combine

class GoogleBooksService: MediaSearchService {
    
    static let shared = GoogleBooksService()
    typealias Item = BookItem
    
    func search(query: String) -> AnyPublisher<[BookItem], Error> {
        searchBooks(query: query)
    }
    
    func searchBooks(query: String) -> AnyPublisher<[BookItem], Error> {
        let queryEncoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let urlString = "https://www.googleapis.com/books/v1/volumes?q=\(queryEncoded)"
        
        guard let url = URL(string: urlString) else {
            return Fail(error: URLError(.badURL))
                .eraseToAnyPublisher()
        }
        
        return URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: GoogleBookResponse.self, decoder: JSONDecoder())
            .map { $0.items ?? [] }
            .eraseToAnyPublisher()
    }
}
