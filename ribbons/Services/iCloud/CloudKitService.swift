//
//  CloudKitService.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 14/08/25.
//


import Foundation
import CloudKit

import Foundation
import CloudKit

final class CloudKitService {
    static let shared = CloudKitService()
    private init() {}
    
    private let publicDB = CKContainer.default().publicCloudDatabase
    
    // MARK: - Salvar genérico
    func save(record: CKRecord, completion: @escaping (Result<CKRecord, Error>) -> Void) {
        publicDB.save(record) { savedRecord, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(error))
                } else if let savedRecord = savedRecord {
                    completion(.success(savedRecord))
                }
            }
        }
    }
    
    func save(recordType: String, fields: [String: CKRecordValue], completion: @escaping (Result<CKRecord, Error>) -> Void) {
        let record = CKRecord(recordType: recordType)
        fields.forEach { record[$0] = $1 }
        
        publicDB.save(record) { savedRecord, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(error))
                } else if let savedRecord = savedRecord {
                    completion(.success(savedRecord))
                }
            }
        }
    }
    
    // MARK: - Buscar genérico
    func fetch(recordType: String, predicate: NSPredicate, resultsLimit: Int = 10, completion: @escaping (Result<[CKRecord], Error>) -> Void) {
        let query = CKQuery(recordType: recordType, predicate: predicate)
        
        publicDB.fetch(withQuery: query, inZoneWith: nil, desiredKeys: nil, resultsLimit: resultsLimit) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let queryResult):
                    let records = queryResult.matchResults.compactMap { try? $0.1.get() }
                    completion(.success(records))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        }
    }
    
    // MARK: - Atualizar genérico
    func update(recordID: CKRecord.ID, modify: @escaping (CKRecord) -> Void, completion: @escaping (Result<CKRecord, Error>) -> Void) {
        publicDB.fetch(withRecordID: recordID) { record, error in
            if let record = record {
                modify(record)
                self.publicDB.save(record) { savedRecord, error in
                    DispatchQueue.main.async {
                        if let error = error {
                            completion(.failure(error))
                        } else if let savedRecord = savedRecord {
                            completion(.success(savedRecord))
                        }
                    }
                }
            } else if let error = error {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }
}


//final class CloudKitService {
//    static let shared = CloudKitService()
//    private init() {}
//    
//    private let container = CKContainer.default()
//    private let publicDB = CKContainer.default().publicCloudDatabase
//    
//    // MARK: Salva Usuário
//    func saveUser(userId: String, email: String?, completion: @escaping (Result<Void, Error>) -> Void) {
//        let record = CKRecord(recordType: "User")
//        record["userId"] = userId as CKRecordValue
//        if let email = email {
//            record["email"] = email as CKRecordValue
//        }
//        
//        publicDB.save(record) { _, error in
//            DispatchQueue.main.async {
//                if let error = error {
//                    completion(.failure(error))
//                } else {
//                    completion(.success(()))
//                }
//            }
//        }
//    }
//    
//    // MARK: - Busca Usuário
//    func fetchUser(userId: String, completion: @escaping (CKRecord?) -> Void) {
//        let predicate = NSPredicate(format: "userId == %@", userId)
//        let query = CKQuery(recordType: "User", predicate: predicate)
//        publicDB.fetch(
//            withQuery: query,
//            inZoneWith: nil,
//            desiredKeys: nil,
//            resultsLimit: 1
//        ) { result in
//            DispatchQueue.main.async {
//                switch result {
//                case .success(let queryResult):
//                    // Pega o primeiro CKRecord que teve sucesso
//                    let record = queryResult.matchResults.compactMap { try? $0.1.get() }.first
//                    completion(record)
//                case .failure(let error):
//                    print("Erro ao buscar registro: \(error)")
//                    completion(nil)
//                }
//            }
//        }
//    }
//    
//    // MARK: - Função Genérica de Atualização
//    private func updateUserField(
//        userId: String,
//        modify: @escaping (CKRecord) -> Void,
//        completion: @escaping (Result<Void, Error>) -> Void
//    ) {
//        fetchUser(userId: userId) { [weak self] record in
//            guard let self = self else { return }
//            guard let record = record else {
//                completion(.failure(NSError(
//                    domain: "UserNotFound",
//                    code: 404,
//                    userInfo: [NSLocalizedDescriptionKey: "Usuário não encontrado."]
//                )))
//                return
//            }
//            
//            modify(record) // Aplica as mudanças específicas
//            
//            self.publicDB.save(record) { _, error in
//                DispatchQueue.main.async {
//                    if let error = error {
//                        completion(.failure(error))
//                    } else {
//                        completion(.success(()))
//                    }
//                }
//            }
//        }
//    }
//    
//    // MARK: - Atualiza Nome
//    func updateUserName(userId: String, name: String?, completion: @escaping (Result<Void, Error>) -> Void) {
//        updateUserField(userId: userId, modify: { record in
//            if let name = name {
//                record["name"] = name as CKRecordValue
//            }
//        }, completion: completion)
//    }
//    
//    // MARK: - Atualiza Foto
//    func updateUserPhoto(userId: String, profilePic: Data?, completion: @escaping (Result<Void, Error>) -> Void) {
//        updateUserField(userId: userId, modify: { record in
//            if let profilePic = profilePic {
//                let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".jpg")
//                try? profilePic.write(to: tempURL)
//                record["profilePic"] = CKAsset(fileURL: tempURL)
//            }
//        }, completion: completion)
//    }
//}
