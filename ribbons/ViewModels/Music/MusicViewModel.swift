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
    @Published var isMusicAuthorized: Bool = false
    @Published var statusMessage: String = "Aguardando autorização"
    
    private var authorizationStatus: MusicAuthorization.Status = .notDetermined
    
    init() {
        checkAuthorizationStatus()
    }
    
    func checkAuthorizationStatus() {
        authorizationStatus =  MusicAuthorization.currentStatus
        isMusicAuthorized = (authorizationStatus == .authorized)
        statusMessage = isMusicAuthorized ? "Acesso autorizado" : "Aguardando autorização"
    }
    
    func requestMusicAuthorization() async {
        authorizationStatus = MusicAuthorization.currentStatus
        
        switch authorizationStatus {
        case .notDetermined:
            let newStatus = await MusicAuthorization.request()
            authorizationStatus = newStatus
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
        
        if authorizationStatus == .authorized {
                await MainActor.run {
                    isMusicAuthorized = true
                }
            }
    }
    
    private func updateStatus(_ status: MusicAuthorization.Status) {
        isMusicAuthorized = (status == .authorized)
        statusMessage = isMusicAuthorized ? "Acesso autorizado" : "Aguardando autorização"
    }
    
    private func openAppSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString),
              UIApplication.shared.canOpenURL(url) else { return }
        UIApplication.shared.open(url)
    }
}
