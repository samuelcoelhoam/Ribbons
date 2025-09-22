//
//  UserDefaults+Permissions.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 10/08/25.
//
import Foundation
extension UserDefaults {
    func permissionStatus(forKey key: String) -> PermissionStatus {
        if let raw = string(forKey: key), let status = PermissionStatus(rawValue: raw) {
            return status
        }
        return .undefined
    }
    
    func musicService(forKey key: String) -> MusicService {
        if let raw = string(forKey: key), let service = MusicService(rawValue: raw) {
            return service
        }
        return .undefined
    }
    
    func setPermissionStatus(_ status: PermissionStatus, forKey key: String) {
        set(status.rawValue, forKey: key)
    }
    
    func setMusicService(_ service: MusicService, forKey key: String) {
        set(service.rawValue, forKey: key)
    }
    
    func hasPermission(for service: Service) -> Bool {
         let status = permissionStatus(forKey: service.permissionKey)
        
        if status == .allowed {
            return true
        } else {
            return false
        }
    }
    
}
