//
//  FlashImageService.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 17/10/25.
//


import CloudKit
import UIKit

class FlashImageService {
    static let shared = FlashImageService()
    private init() {}
    
    private var cache: [CKRecord.ID: UIImage] = [:]
    
    func fetchImage(for reference: CKRecord.Reference, completion: @escaping (UIImage?) -> Void) {
        let id = reference.recordID
        
        // Verifica cache primeiro
        if let cached = cache[id] {
            completion(cached)
            return
        }
        
        // Busca o record no CloudKit
        let db = CKContainer.default().publicCloudDatabase
        db.fetch(withRecordID: id) { record, error in
            guard let record = record,
                  let asset = record["file"] as? CKAsset,
                  let fileURL = asset.fileURL,
                  let image = UIImage(contentsOfFile: fileURL.path)
            else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            
            // Salva no cache
            self.cache[id] = image
            
            DispatchQueue.main.async {
                completion(image)
            }
        }
    }
}
