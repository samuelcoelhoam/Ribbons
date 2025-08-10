//
//  GoogleBooksService.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 09/08/25.
//

import Foundation
import Combine

class GoogleBooksService {
    static let shared = GoogleBooksService()
    
    func searchBooks(query: String) -> AnyPublisher<[BookItem], Error> {
        let queryEncoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let urlString = "https://www.googleapis.com/books/v1/volumes?q=\(queryEncoded)"
        
        guard let url = URL(string: urlString) else {
            return Fail(error: URLError(.badURL))
                .eraseToAnyPublisher()
        }
        
        return URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .handleEvents(receiveOutput: { data in
                if let jsonString = String(data: data, encoding: .utf8) {
                    print("JSON recebido: \(jsonString)")
                }
            })
            .decode(type: GoogleBookResponse.self, decoder: JSONDecoder())
            .map { $0.items ?? [] }
            .eraseToAnyPublisher()
    }
}
