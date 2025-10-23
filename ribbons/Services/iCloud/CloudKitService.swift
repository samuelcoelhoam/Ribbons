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
    
    
     private let container = CKContainer.default()
     
     var privateDB: CKDatabase { container.privateCloudDatabase }
     var publicDB: CKDatabase { container.publicCloudDatabase }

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
    
    func save(record: CKRecord, in database: CKDatabase, completion: @escaping (Result<CKRecord, Error>) -> Void) {
            database.save(record) { savedRecord, error in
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
    
    func update(in database: CKDatabase, recordID: CKRecord.ID, modify: @escaping (CKRecord) -> Void, completion: @escaping (Result<Void, Error>) -> Void) {
           database.fetch(withRecordID: recordID) { record, error in
               guard let record = record, error == nil else {
                   completion(.failure(error ?? NSError(domain: "FetchError", code: -1)))
                   return
               }
               modify(record)
               database.save(record) { _, error in
                   if let error = error {
                       completion(.failure(error))
                   } else {
                       completion(.success(()))
                   }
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

extension CloudKitService {
    func addViewer(toFlash flash: Flash, viewer: CKRecord.Reference, completion: @escaping (Result<Flash, Error>) -> Void) {
        update(recordID: flash.id) { record in
            var viewedBy = record["viewedBy"] as? [CKRecord.Reference] ?? []
            
            // Verifica se o viewer já está na lista
            if !viewedBy.contains(where: { $0.recordID == viewer.recordID }) {
                viewedBy.append(viewer)
                record["viewedBy"] = viewedBy
            }
        } completion: { result in
            switch result {
            case .success(let savedRecord):
                let updatedFlash = Flash(record: savedRecord)
                completion(.success(updatedFlash))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}

extension CloudKitService {
    func subscribeToFlashes(for userRefs: [CKRecord.Reference]) {
        let predicate = NSPredicate(format: "user IN %@", userRefs)
        let subscription = CKQuerySubscription(
            recordType: "Flash",
            predicate: predicate,
            subscriptionID: "flash-changes",
            options: [.firesOnRecordCreation, .firesOnRecordUpdate, .firesOnRecordDeletion]
        )
        
        let notificationInfo = CKSubscription.NotificationInfo()
        notificationInfo.shouldSendContentAvailable = true  // silenciosa (background)
        
        subscription.notificationInfo = notificationInfo
        
        CKContainer.default().publicCloudDatabase.save(subscription) { _, error in
            if let error = error {
                print("⚠️ Erro ao criar subscription: \(error.localizedDescription)")
            } else {
                print("✅ Subscription de Flash criada com sucesso.")
            }
        }
    }
}
