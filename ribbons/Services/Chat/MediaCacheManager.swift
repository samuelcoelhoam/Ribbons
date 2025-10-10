//
//  MediaCacheManager.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 09/10/25.
//


import Foundation
import UIKit

final class MediaCacheManager {
    static let shared = MediaCacheManager()
    private init() {}
    
    private let cacheFolder: URL = {
        let folder = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("MediaCache")
        if !FileManager.default.fileExists(atPath: folder.path) {
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        }
        return folder
    }()
    
    func cachedURL(for recordName: String, ext: String) -> URL {
        cacheFolder.appendingPathComponent("\(recordName).\(ext)")
    }
    
    func hasCachedFile(for recordName: String, ext: String) -> Bool {
        FileManager.default.fileExists(atPath: cachedURL(for: recordName, ext: ext).path)
    }
    
    func save(data: Data, recordName: String, ext: String) -> URL? {
        let url = cachedURL(for: recordName, ext: ext)
        do {
            try data.write(to: url)
            return url
        } catch {
            print("Erro ao salvar cache: \(error)")
            return nil
        }
    }
    
    func loadData(for recordName: String, ext: String) -> Data? {
        let url = cachedURL(for: recordName, ext: ext)
        return try? Data(contentsOf: url)
    }
    
    func getFileURL(for recordName: String, ext: String) -> URL? {
        let url = cachedURL(for: recordName, ext: ext)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }
    
    func clearCache() {
        try? FileManager.default.removeItem(at: cacheFolder)
        try? FileManager.default.createDirectory(at: cacheFolder, withIntermediateDirectories: true)
    }
}