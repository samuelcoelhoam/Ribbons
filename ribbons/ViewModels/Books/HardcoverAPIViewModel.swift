//
//  HardcoverAPIViewModel.swift
//  ribbons
//

import SwiftUI
import Apollo
import HardcoverAPI

class HardcoverAPIViewModel: ObservableObject {
    @Published var books: [BookQuery.Data.Me.User_book.Book] = []
    @Published var apiKey: String = ""
    @Published var savedMessage: String?
    @Published var isBookAuthorized: PermissionStatus
    private let userDefaultsKey = PermissionAccess.bookPermission
    
    init() {
        isBookAuthorized = UserDefaults.standard.permissionStatus(forKey: userDefaultsKey)
    }
    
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
    
    private func updatePermissionStatus(_ status: PermissionStatus) {
        isBookAuthorized = status
        UserDefaults.standard.setPermissionStatus(status, forKey: userDefaultsKey)
    }
    
    func saveApiKey() {
        guard !apiKey.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        UserDefaults.standard.set(apiKey, forKey: "HardcoverAPIKey")
        savedMessage = "API Key saved successfully!"
        updatePermissionStatus(.allowed)
    }
}
