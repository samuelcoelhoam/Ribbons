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
    private let spotify = SpotifyManager.shared
    @Published var statusMessage: String = "Aguardando autorização"
    
    private var appleMusicAuthorizationStatus: MusicAuthorization.Status = .notDetermined
    
    init() {
        if UserDefaults.standard.bool(forKey: "loggedIn") {
            isMusicAuthorized = .allowed
        }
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
                    UserDefaults.standard.set(true, forKey: "loggedIn")
                    UserDefaults.standard.set(MusicService.apple.rawValue, forKey: userDefaultsKey)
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
        
        spotify.getWebToken(code: code)
        
        UserDefaults.standard.set(true, forKey: "loggedIn")
    }
}
