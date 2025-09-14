//
//  CloudKitService.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 14/08/25.
//

import Foundation
import CloudKit
import os

final class CloudKitService {
    static let shared = CloudKitService()
    
    var logger = Logger()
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
    
    // MARK: - Buscar Genérico Paginação
    
    func fetchAll(recordType: String,
                  predicate: NSPredicate,
                  completion: @escaping (Result<[CKRecord], Error>) -> Void) {
        
        var allRecords: [CKRecord] = []
        
        let query = CKQuery(recordType: recordType, predicate: predicate)
        let operation = CKQueryOperation(query: query)
        operation.resultsLimit = CKQueryOperation.maximumResults
        
        operation.recordMatchedBlock = { _, result in
            if case .success(let record) = result {
                allRecords.append(record)
            }
        }
        
        operation.queryResultBlock = { result in
            switch result {
            case .success(let cursor):
                if let cursor = cursor {
                    let nextOp = CKQueryOperation(cursor: cursor)
                    nextOp.recordMatchedBlock = operation.recordMatchedBlock
                    nextOp.queryResultBlock = operation.queryResultBlock
                    self.publicDB.add(nextOp)
                } else {
                    DispatchQueue.main.async { completion(.success(allRecords)) }
                }
            case .failure(let error):
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
        
        publicDB.add(operation)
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
    
    // MARK: Delete Genérico
    
    func delete(recordID: CKRecord.ID, completion: @escaping (Result<CKRecord.ID, Error>) -> Void) {
        publicDB.delete(withRecordID: recordID) { deletedRecordID, error in
            DispatchQueue.main.async {
                if let deletedRecordID = deletedRecordID {
                    completion(.success(deletedRecordID))
                } else if let error = error {
                    completion(.failure(error))
                }
            }
        }
    }
    
    // MARK: Delete Genérico com Predicado
        
    func delete(recordType: String,
                predicate: NSPredicate,
                resultsLimit: Int = 100,
                completion: @escaping (Result<[CKRecord], Error>) -> Void) {
        
        fetch(recordType: recordType, predicate: predicate) { result in
            switch result {
            case .success(let records):
                Task {
                    do {
                        var deletedRecords: [CKRecord] = []
                        
                        try await withThrowingTaskGroup(of: CKRecord.self) { group in
                            for record in records {
                                group.addTask {
                                    try await self.publicDB.deleteRecord(withID: record.recordID)
                                    return record
                                }
                            }
                            
                            for try await deleted in group {
                                deletedRecords.append(deleted)
                            }
                        }
                        
                        DispatchQueue.main.async {
                            completion(.success(deletedRecords))
                        }
                    } catch {
                        DispatchQueue.main.async {
                            completion(.failure(error))
                        }
                    }
                }
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    // MARK: Delete Genérico com Paginaçào
    
    func deleteAll(recordType: String,
                   predicate: NSPredicate,
                   completion: @escaping (Result<[CKRecord], Error>) -> Void) {
        
        fetchAll(recordType: recordType, predicate: predicate) { result in
            switch result {
            case .success(let records):
                Task {
                    do {
                        var deletedRecords: [CKRecord] = []
                        
                        try await withThrowingTaskGroup(of: CKRecord.self) { group in
                            for record in records {
                                group.addTask {
                                    try await self.publicDB.deleteRecord(withID: record.recordID)
                                    return record
                                }
                            }
                            
                            for try await deleted in group {
                                deletedRecords.append(deleted)
                            }
                        }
                        
                        DispatchQueue.main.async {
                            completion(.success(deletedRecords))
                        }
                    } catch {
                        DispatchQueue.main.async {
                            completion(.failure(error))
                        }
                    }
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }


}
