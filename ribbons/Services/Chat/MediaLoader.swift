//
//  MediaLoader.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 06/10/25.
//


import Foundation
import UIKit
import CloudKit

final class MediaLoader {
    static let shared = MediaLoader()
    private init() {}
    
    private var imageCache = NSCache<NSString, UIImage>()
    private var urlCache = NSCache<NSString, NSURL>()
    
    func loadImage(recordName: String, recordType: String = "Photo", completion: @escaping (UIImage?) -> Void) {
        if let cachedData = MediaCacheManager.shared.loadData(for: recordName, ext: "jpg"),
           let image = UIImage(data: cachedData) {
            completion(image)
            return
        }

        let recordID = CKRecord.ID(recordName: recordName)
        let predicate = NSPredicate(format: "recordID == %@", recordID)

        CloudKitService.shared.fetch(recordType: recordType, predicate: predicate) { result in
            switch result {
            case .success(let records):
                guard let record = records.first,
                      let asset = record["file"] as? CKAsset,
                      let fileURL = asset.fileURL,
                      let data = try? Data(contentsOf: fileURL),
                      let image = UIImage(data: data) else {
                    DispatchQueue.main.async { completion(nil) }
                    return
                }
                _ = MediaCacheManager.shared.save(data: data, recordName: recordName, ext: "jpg")
                DispatchQueue.main.async { completion(image) }
            case .failure:
                DispatchQueue.main.async { completion(nil) }
            }
        }
    }
    
//    func loadImage(recordName: String, recordType: String = "Photo", completion: @escaping (UIImage?) -> Void) {
//        if let cached = imageCache.object(forKey: recordName as NSString) {
//            completion(cached)
//            return
//        }
//        let recordID = CKRecord.ID(recordName: recordName)
//        let predicate = NSPredicate(format: "recordID == %@", recordID)
//        CloudKitService.shared.fetch(recordType: recordType, predicate: predicate) { result in
//            switch result {
//            case .success(let records):
//                if let record = records.first,
//                   let asset = record["file"] as? CKAsset,
//                   let fileURL = asset.fileURL,
//                   let data = try? Data(contentsOf: fileURL),
//                   let img = UIImage(data: data) {
//                    self.imageCache.setObject(img, forKey: recordName as NSString)
//                    DispatchQueue.main.async { completion(img) }
//                    return
//                }
//                DispatchQueue.main.async { completion(nil) }
//            case .failure:
//                DispatchQueue.main.async { completion(nil) }
//            }
//        }
//    }
    
    func loadFileURL(recordName: String, recordType: String, completion: @escaping (URL?) -> Void) {
        let ext = recordType.lowercased() == "audio" ? "m4a" :
                  recordType.lowercased() == "video" ? "mov" : "dat"

        if let cachedURL = MediaCacheManager.shared.getFileURL(for: recordName, ext: ext) {
            completion(cachedURL)
            return
        }

        let recordID = CKRecord.ID(recordName: recordName)
        let predicate = NSPredicate(format: "recordID == %@", recordID)

        CloudKitService.shared.fetch(recordType: recordType, predicate: predicate) { result in
            switch result {
            case .success(let records):
                guard let record = records.first,
                      let asset = record["file"] as? CKAsset,
                      let fileURL = asset.fileURL,
                      let data = try? Data(contentsOf: fileURL) else {
                    DispatchQueue.main.async { completion(nil) }
                    return
                }
                if let saved = MediaCacheManager.shared.save(data: data, recordName: recordName, ext: ext) {
                    DispatchQueue.main.async { completion(saved) }
                } else {
                    DispatchQueue.main.async { completion(nil) }
                }
            case .failure:
                DispatchQueue.main.async { completion(nil) }
            }
        }
    }
    
//    func loadFileURL(recordName: String, recordType: String, completion: @escaping (URL?) -> Void) {
//        if let cached = urlCache.object(forKey: recordName as NSString) {
//            completion(cached as URL)
//            return
//        }
//        let recordID = CKRecord.ID(recordName: recordName)
//        let predicate = NSPredicate(format: "recordID == %@", recordID)
//        CloudKitService.shared.fetch(recordType: recordType, predicate: predicate) { result in
//            switch result {
//            case .success(let records):
//                if let record = records.first,
//                   let asset = record["file"] as? CKAsset,
//                   let fileURL = asset.fileURL {
//                    
//                    let ext = (fileURL.pathExtension.isEmpty ? recordType.lowercased() : fileURL.pathExtension)
//                    let tempURL = FileManager.default.temporaryDirectory
//                        .appendingPathComponent("media_\(UUID().uuidString).\(ext)")
//                    do {
//                        try FileManager.default.copyItem(at: fileURL, to: tempURL)
//                        self.urlCache.setObject(tempURL as NSURL, forKey: recordName as NSString)
//                        DispatchQueue.main.async { completion(tempURL) }
//                        return
//                    } catch {
//                        DispatchQueue.main.async { completion(nil) }
//                        return
//                    }
//                }
//                DispatchQueue.main.async { completion(nil) }
//            case .failure:
//                DispatchQueue.main.async { completion(nil) }
//            }
//        }
//    }
}
