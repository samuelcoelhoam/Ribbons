//
//  OpenLibraryService.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 09/08/25.
//

import Foundation
import Combine

class OpenLibraryService {
    
    static let shared = OpenLibraryService()
    
    func searchBooks(query: String) -> AnyPublisher<[BookDoc], any Error> {
        let queryEncoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let urlString = "https://openlibrary.org/search.json?q=\(queryEncoded)"
        
        guard let url = URL(string: urlString) else {
            return Fail(error: URLError(.badURL))
                .eraseToAnyPublisher()
        }
        
        return URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: OpenLibraryResponse.self, decoder: JSONDecoder())
            .map { $0.docs }
            .eraseToAnyPublisher()
    }
}
