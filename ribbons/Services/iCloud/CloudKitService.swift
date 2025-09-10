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
    func fetch(recordType: String, predicate: NSPredicate, resultsLimit: Int = 100, completion: @escaping (Result<[CKRecord], Error>) -> Void) {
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
    
    //MARK: Buscar por ID
    func fetch(recordID: CKRecord.ID, completion: @escaping (Result<CKRecord, Error>) -> Void) {
        publicDB.fetch(withRecordID: recordID) { record, error in
            DispatchQueue.main.async {
                if let record = record {
                    completion(.success(record))
                } else if let error = error {
                    completion(.failure(error))
                }
            }
        }
    }
    
    //MARK: Checa se existe
    func fetchIfExists(recordID: CKRecord.ID, completion: @escaping (CKRecord?) -> Void) {
        publicDB.fetch(withRecordID: recordID) { record, error in
            DispatchQueue.main.async {
                if let newRecord = record {
                    completion(newRecord)
                } else {
                    if let ckError = error as? CKError, ckError.code == .unknownItem {
                        completion(nil)
                    } else {
                        completion(nil)
                    }
                }
            }
        }
    }

}
