//
//  HardcoverService.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 10/08/25.
//

import Foundation
import Apollo
import ApolloAPI
import ApolloWebSocket
import HardcoverAPI

class StatusCodeOverrideInterceptor: ApolloInterceptor {
    var id: String
    
    init() {
        self.id = UUID().uuidString
    }
    
    func interceptAsync<Operation>(
        chain: RequestChain,
        request: HTTPRequest<Operation>,
        response: HTTPResponse<Operation>?,
        completion: @escaping (Result<GraphQLResult<Operation.Data>, Error>) -> Void
    ) where Operation : GraphQLOperation {
        chain.proceedAsync(
            request: request,
            response: response,
            interceptor: self
        ) { result in
            if case .success(let graphqlResult) = result,
               let data = graphqlResult.data,
               !data.__data._data.isEmpty {
                completion(.success(graphqlResult))
            } else {
                completion(result)
            }
        }
    }
}

class NetworkInterceptorsProvider: DefaultInterceptorProvider {
    
    let interceptors: [ApolloInterceptor]
    
    init(interceptors: [ApolloInterceptor], store: ApolloStore) {
        self.interceptors = interceptors
        super.init(store: store)
    }
    
    override func interceptors<Operation>(for operation: Operation) -> [ApolloInterceptor] where Operation : GraphQLOperation {
        var interceptors = super.interceptors(for: operation)
        self.interceptors.forEach { interceptor in
            interceptors.insert(interceptor, at: 0)
        }
        return interceptors
    }
}

class TokenInterceptor: ApolloInterceptor {
    var id: String
    
    let token: String
    
    init(token: String) {
        self.token = token
        self.id = UUID().uuidString
    }
    
    func interceptAsync<Operation>(
        chain: RequestChain,
        request: HTTPRequest<Operation>,
        response: HTTPResponse<Operation>?,
        completion: @escaping (Result<GraphQLResult<Operation.Data>, Error>) -> Void) where Operation : GraphQLOperation {
            request.addHeader(name: "Authorization", value: "\(token)")
            request.addHeader(name: "Content-Type", value: "application/json")
            print("✅ Token adicionado:", "\(token)")
            print("🔍 Headers completos:", request.additionalHeaders)
            chain.proceedAsync(request: request, response: response, interceptor: self, completion: completion)
    }
    
}

class RequestLoggingInterceptor: ApolloInterceptor {
    var id: String
    
    init() {
        self.id = UUID().uuidString
    }
    
    func interceptAsync<Operation>(
        chain: RequestChain,
        request: HTTPRequest<Operation>,
        response: HTTPResponse<Operation>?,
        completion: @escaping (Result<GraphQLResult<Operation.Data>, Error>) -> Void
    ) where Operation : GraphQLOperation {
        print("🌐 Requisição enviada:")
        print("URL:", request.graphQLEndpoint)
        print("Headers:", request.additionalHeaders)
        print("Body:", request.operation)
        chain.proceedAsync(request: request, response: response, interceptor: self, completion: completion)
    }
}


class HardcoverService {
    
    static let shared = HardcoverService()
    
    private init() {}
    
    private func getToken() -> String {
        UserDefaults.standard.string(forKey: "HardcoverAPIKey") ?? ""
    }
    
    lazy var apollo: ApolloClient = {
        let endpointURL = URL(string: "https://api.hardcover.app/v1/graphql")!
        let store = ApolloStore()
        
        let token = getToken()
        
        let interceptorProvider = NetworkInterceptorsProvider(
            interceptors: [
                TokenInterceptor(token: token),
                RequestLoggingInterceptor(),
                StatusCodeOverrideInterceptor()
            ],
            store: store
        )
        
        let networkTransport = RequestChainNetworkTransport(
            interceptorProvider: interceptorProvider,
            endpointURL: endpointURL
        )
        
        return ApolloClient(networkTransport: networkTransport, store: store)
    }()
    
    private func getBooks(completion: @escaping ([BookQuery.Data.Me.User_book.Book]?) -> Void) {
        apollo.fetch(query: BookQuery()) { result in
            switch result {
            case .success(let graphqlResult):
                if let data = graphqlResult.data,
                   let userBooks = data.me.first?.user_books {
                    let books = userBooks.compactMap { $0.book }
                    completion(books)
                }
                
                if let errors = graphqlResult.errors, !errors.isEmpty {
                    print("GraphQL errors:")
                    errors.forEach {
                        print($0.localizedDescription)
                    }
                }
            case .failure(let error):
                completion(nil)
                print(error.localizedDescription)
            }
        }
    }
    
    func makeRequestWithURL() {
        let url = URL(string: "https://api.hardcover.app/v1/graphql")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.addValue(getToken(), forHTTPHeaderField: "Authorization")

        let query = """
        {
          me {
            user_books {
              book {
                title
              }
            }
          }
        }
        """

        request.httpBody = try! JSONSerialization.data(withJSONObject: ["query": query])

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Erro:", error)
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                print("Status Code:", httpResponse.statusCode)
            }
            
            if let data = data {
                print("Resposta:", String(data: data, encoding: .utf8) ?? "")
            }
        }.resume()
    }
}
