//
//  MusicViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import MusicKit
import UIKit

@MainActor
class MusicViewModel: ObservableObject {
    @Published var isMusicAuthorized: PermissionStatus = .undefined
    @Published var statusMessage: String = "Aguardando autorização"
    
    private var appleMusicAuthorizationStatus: MusicAuthorization.Status = .notDetermined
    
    init() {
        checkAppleMusicAuthorizationStatus()
    }
    
    func checkAppleMusicAuthorizationStatus() {
        appleMusicAuthorizationStatus =  MusicAuthorization.currentStatus
        isMusicAuthorized = (appleMusicAuthorizationStatus == .authorized) ? .allowed : isMusicAuthorized
        statusMessage = isMusicAuthorized == .allowed ? "Acesso autorizado" : "Aguardando autorização"
    }
    
    func requestAppleMusicAuthorization() async {
        appleMusicAuthorizationStatus = MusicAuthorization.currentStatus
        
        switch appleMusicAuthorizationStatus {
        case .notDetermined:
            let newStatus = await MusicAuthorization.request()
            appleMusicAuthorizationStatus = newStatus
            updateStatus(newStatus)
            
        case .denied:
            openAppSettings()
            
        case .restricted:
            statusMessage = "O acesso à mídia está restrito."
            
        case .authorized:
             updateStatus(.authorized)
            
        @unknown default:
            break
        }
        
        if appleMusicAuthorizationStatus == .authorized {
                await MainActor.run {
                    isMusicAuthorized = .allowed
                }
            }
    }
    
    private func updateStatus(_ status: MusicAuthorization.Status) {
        isMusicAuthorized = (appleMusicAuthorizationStatus == .authorized) ? .allowed : isMusicAuthorized
        statusMessage = (isMusicAuthorized == .allowed) ? "Acesso autorizado" : "Aguardando autorização"
    }
    
    private func openAppSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString),
              UIApplication.shared.canOpenURL(url) else { return }
        UIApplication.shared.open(url)
    }
}
