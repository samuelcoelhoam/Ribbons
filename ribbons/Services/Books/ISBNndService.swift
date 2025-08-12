import Foundation
import Combine

class ISBNdbService: BookServiceProtocol {
    private let apiKey = "63144_fa22e81e43613657e92a543805880879"
    private let baseURL = "https://api2.isbndb.com"
    
    static let shared = ISBNdbService()
    
    func searchBooks(query title: String) -> AnyPublisher<[BookFromAPI], Error> {
        guard let encodedTitle = title.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(baseURL)/books/\(encodedTitle)?page=1&pageSize=20&shouldMatchAll=0") else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "accept")
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .tryMap { output in
                if let response = output.response as? HTTPURLResponse {
                    print("Status code:", response.statusCode)
                    guard 200..<300 ~= response.statusCode else {
                        throw URLError(.badServerResponse)
                    }
                }
                return output.data
            }
            .decode(type: ISBNdbSearchResponse.self, decoder: JSONDecoder())
            .map { $0.books ?? [] }
            .eraseToAnyPublisher()
    }
}

