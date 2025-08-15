//
//  CloudKitService.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 14/08/25.
//


import Foundation
import CloudKit

final class CloudKitService {
    static let shared = CloudKitService()
    private init() {}
    
    private let container = CKContainer.default()
    private let publicDB = CKContainer.default().publicCloudDatabase
    
    func saveUser(userId: String, email: String?, completion: @escaping (Result<Void, Error>) -> Void) {
        let record = CKRecord(recordType: "User")
        record["userId"] = userId as CKRecordValue
        if let email = email {
            record["email"] = email as CKRecordValue
        }
        
        publicDB.save(record) { _, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(error))
                } else {
                    completion(.success(()))
                }
            }
        }
    }
    
    func fetchUser(userId: String, completion: @escaping (CKRecord?) -> Void) {
        let predicate = NSPredicate(format: "userId == %@", userId)
        let query = CKQuery(recordType: "User", predicate: predicate)
        publicDB.fetch(
            withQuery: query,
            inZoneWith: nil,
            desiredKeys: nil,
            resultsLimit: 1
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let queryResult):
                    // Pega o primeiro CKRecord que teve sucesso
                    let record = queryResult.matchResults.compactMap { try? $0.1.get() }.first
                    completion(record)
                case .failure(let error):
                    print("Erro ao buscar registro: \(error)")
                    completion(nil)
                }
            }
        }
    }
}
