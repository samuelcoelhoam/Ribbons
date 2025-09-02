//
//  HardcoverAPIViewModel.swift
//  ribbons
//

import SwiftUI
import Apollo
import HardcoverAPI
import CloudKit

class HardcoverAPIViewModel: ObservableObject {
    @Published var books: [BookQuery.Data.Me.User_book.Book] = []
    @Published var apiKey: String = ""
    @Published var savedMessage: String?
    @Published var isBookAuthorized: PermissionStatus
    private var userId: String
    private let userDefaultsKey = PermissionAccess.bookPermission
    
    init(userId: String) {
        self.userId = userId
        isBookAuthorized = UserDefaults.standard.permissionStatus(forKey: userDefaultsKey)
    }
    
    func updateUserId(_ id: String) {
        self.userId = id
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
    
    func updatePermissionStatus(_ status: PermissionStatus) {
        isBookAuthorized = status
        UserDefaults.standard.setPermissionStatus(status, forKey: userDefaultsKey)
    }
    
    func saveApiKey() {
        guard !apiKey.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        UserDefaults.standard.set(apiKey, forKey: "HardcoverAPIKey")
        updatePermissionStatus(.allowed)
        
        if let data = apiKey.data(using: .utf8) {
            KeychainHelper.shared.save(data, service: "hardCover", account: "userKey")
        }
        let recordID = CKRecord.ID(recordName: userId)
        
        CloudKitService.shared.update(recordID: recordID, modify: { record in
            record["hardcoverKey"] = self.apiKey as CKRecordValue
            
        }) { result in
            switch result {
            case .success:
                print("Key do HardCover salvo com sucesso!")
            case .failure(let error):
                print("Erro ao salvar Key do HardCover: \(error)")
            }
        }
        
    }
}

////
////  HardcoverAPIViewModel.swift
////  ribbons
////
//
//import SwiftUI
//import Apollo
//import HardcoverAPI
//import CloudKit
//
//class HardcoverAPIViewModel: ObservableObject {
//    @Published var books: [BookQuery.Data.Me.User_book.Book] = []
//    @Published var apiKey: String = ""
//    @Published var savedMessage: String?
//    @Published var isBookAuthorized: PermissionStatus
//
//    private var userId: String
//    private let userDefaultsKey = PermissionAccess.bookPermission
//
//    init(userId: String) {
//        self.userId = userId
//        isBookAuthorized = UserDefaults.standard.permissionStatus(forKey: userDefaultsKey)
//    }
//
//    func fetchBooks() {
//        HardcoverService.shared.apollo.fetch(query: BookQuery()) { [weak self] result in
//            DispatchQueue.main.async {
//                switch result {
//                case .success(let response):
//                    if let books = response.data?.me.first?.user_books.compactMap({ $0.book }) {
//                        self?.books = books
//                        print("Livros carregados:", books.count)
//                    }
//                case .failure(let error):
//                    print("Fetch error:", error.localizedDescription)
//                }
//            }
//        }
//    }
//
//    private func updatePermissionStatus(_ status: PermissionStatus) {
//        isBookAuthorized = status
//        UserDefaults.standard.setPermissionStatus(status, forKey: userDefaultsKey)
//    }
//
//    func saveApiKey() {
//        guard !apiKey.trimmingCharacters(in: .whitespaces).isEmpty else { return }
//        savedMessage = "API Key saved successfully!"
//        updatePermissionStatus(.allowed)
//
//        if let data = apiKey.data(using: .utf8) {
//            KeychainHelper.shared.save(data, service: "hardCover", account: "userKey")
//        }
//        let recordID = CKRecord.ID(recordName: userId)
//
//        CloudKitService.shared.update(recordID: recordID, modify: { record in
//            record["hardcoverKey"] = self.apiKey as CKRecordValue
//
//        }) { result in
//            switch result {
//            case .success:
//                print("Key do HardCover salvo com sucesso!")
//            case .failure(let error):
//                print("Erro ao salvar Key do HardCover: \(error)")
//            }
//        }
//
//    }
//}
