//
//  MusicViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import MusicKit
import UIKit
import CloudKit

@MainActor
class MusicViewModel: ObservableObject {
    @Published var isMusicAuthorized: PermissionStatus
    @Published var statusMessage: String = "Aguardando autorização"
    @Published var showNoAppleMusicAccountAlert: Bool = false
    
    private var userId: String?
    private let userDefaultsKey = PermissionAccess.musicPermission
    private let userDefaultsMusicService = ConnectedServices.musicService
    
    private var appleMusicAuthorizationStatus: MusicAuthorization.Status = .notDetermined
    
    init(userRepo: UserRepository = .shared) {
        self.userId =  userRepo.currentUser?.recordID.recordName ?? ""
        self.isMusicAuthorized = UserDefaults.standard.permissionStatus(forKey: PermissionAccess.musicPermission)
        appleMusicAuthorizationStatus =  MusicAuthorization.currentStatus
        
    }
    
    func updateUserId(_ id: String) {
        self.userId = id
    }
    
    func checkAppleMusicAuthorizationStatus() {
        appleMusicAuthorizationStatus =  MusicAuthorization.currentStatus
        let newStatus: PermissionStatus = (appleMusicAuthorizationStatus == .authorized) ? .allowed : .denied
        updatePermissionStatus(newStatus)
    }
    
    func updatePermissionStatus(_ status: PermissionStatus) {
        isMusicAuthorized = status
        UserDefaults.standard.setPermissionStatus(status, forKey: userDefaultsKey)
        statusMessage = (status == .allowed) ? "Acesso autorizado" : "Aguardando autorização"
    }
    
    func verifyAppleMusicSubscription() async {
        do {
            let subscription = try await MusicSubscription.current
            if subscription.canPlayCatalogContent == false {
                showNoAppleMusicAccountAlert = true
            }
        } catch {
            print("Erro ao verificar assinatura Apple Music: \(error)")
            showNoAppleMusicAccountAlert = true
        }
    }

    
    
    
    func requestAppleMusicAuthorization() async {
        appleMusicAuthorizationStatus = MusicAuthorization.currentStatus
        
        switch appleMusicAuthorizationStatus {
        case .notDetermined:
            let newStatusRaw = await MusicAuthorization.request()
            appleMusicAuthorizationStatus = newStatusRaw
            let newStatus: PermissionStatus = (newStatusRaw == .authorized) ? .allowed : .denied
            if (newStatusRaw == .authorized) {
                updatePermissionStatus(newStatus)
            }
            
        case .denied:
            openAppSettings()
            
        case .restricted:
            statusMessage = "O acesso à mídia está restrito."
            
        case .authorized:
            updatePermissionStatus(.allowed)
            
        @unknown default:
            break
        }
        
        if appleMusicAuthorizationStatus == .authorized {
            UserDefaults.standard.setMusicService(.appleMusic, forKey: userDefaultsMusicService)
            await verifyAppleMusicSubscription()
        }
    }
    
    private func openAppSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString),
              UIApplication.shared.canOpenURL(url) else { return }
        UIApplication.shared.open(url)
    }
    
}
