//
//  OpenLibraryService.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 09/08/25.
//

import Foundation
import Combine

class OpenLibraryService: MediaSearchService {
    
    static let shared = OpenLibraryService()
    typealias Item = BookDoc
    
    func search(query: String) -> AnyPublisher<[BookDoc], Error> {
        searchBooks(query: query)
    }
    
    func searchBooks(query: String) -> AnyPublisher<[BookDoc], any Error> {
        let queryEncoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let urlString = "https://openlibrary.org/search.json?q=\(queryEncoded)"
        
        guard let url = URL(string: urlString) else {
            return Fail(error: URLError(.badURL))
                .eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.setValue("RibbonsApp/1.0 (contact: support@ribbons.team)", forHTTPHeaderField: "User-Agent")
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .map(\.data)
            .decode(type: OpenLibraryResponse.self, decoder: JSONDecoder())
            .map { $0.docs }
            .eraseToAnyPublisher()
    }
}
