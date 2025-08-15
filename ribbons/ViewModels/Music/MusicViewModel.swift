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
    @Published var isMusicAuthorized: PermissionStatus
    
    private let userDefaultsKey = PermissionAccess.musicPermission
    private let userDefaultsMusicService = ConnectedServices.musicService
    
    private let spotify = SpotifyManager.shared
    @Published var statusMessage: String = "Aguardando autorização"
    
    private var appleMusicAuthorizationStatus: MusicAuthorization.Status = .notDetermined
    
    init() {
        isMusicAuthorized = UserDefaults.standard.permissionStatus(forKey: userDefaultsKey)
        appleMusicAuthorizationStatus =  MusicAuthorization.currentStatus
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
        }
    }
    
    private func openAppSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString),
              UIApplication.shared.canOpenURL(url) else { return }
        UIApplication.shared.open(url)
    }
    
    func loginWithSpotify() {
        let verifier = spotify.generateCodeVerifier(length: 64)
        let challenge = spotify.generateCodeChallenge(verifier)
        spotify.startSpotifyAuthentication(codeVerifier: verifier, codeChallenge: challenge)
        isMusicAuthorized = .allowed
    }
    
    func handleCallbackURL(_ url: URL) {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let code = components.queryItems?.first(where: { $0.name == "code" })?.value else {
            print("No code found in callback URL")
            return
        }
        
        print("handleou o callback")
        
        spotify.getWebToken(code: code)
//        updatePermissionStatus(.allowed)
        
        
    }
}
