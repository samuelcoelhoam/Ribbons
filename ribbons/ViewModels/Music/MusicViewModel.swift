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
    
    private var userId: String?
    private let spotify = SpotifyManager.shared
    private let userDefaultsKey = PermissionAccess.musicPermission
    private let userDefaultsMusicService = ConnectedServices.musicService
    
    private var appleMusicAuthorizationStatus: MusicAuthorization.Status = .notDetermined
    
    init(userId: String?) {
        self.userId = userId
        self.isMusicAuthorized = UserDefaults.standard.permissionStatus(forKey: PermissionAccess.musicPermission)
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
    
        func updateSpotifyToken(token: String?, completion: @escaping (Bool) -> Void) {
            guard let userId = self.userId else {
                completion(false)
                return
            }
            
            let recordID = CKRecord.ID(recordName: userId)
            
            CloudKitService.shared.update(recordID: recordID, modify: { record in
                if let token = token {
                    record["spotifyToken"] = token as CKRecordValue
                }
            }) { result in
                switch result {
                case .success:
                    print("Token do Spotify atualizado com sucesso!")
                    completion(true)
                case .failure(let error):
                    print("Erro ao atualizar token do Spotify: \(error)")
                    completion(false)
                }
            }
        }
    func updateSpotifyRefreshToken(token: String?, refreshToken: String?, completion: @escaping (Bool) -> Void) {
        guard let userId = self.userId else {
            completion(false)
            return
        }
        
        let recordID = CKRecord.ID(recordName: userId)
        
        CloudKitService.shared.update(recordID: recordID, modify: { record in
            if let token = token {
                record["spotifyToken"] = token as CKRecordValue
            }
            if let refreshToken = refreshToken {
                record["spotifyRefreshToken"] = refreshToken as CKRecordValue
            }
        }) { result in
            switch result {
            case .success:
                print("Token do Spotify atualizado com sucesso!")
                completion(true)
            case .failure(let error):
                print("Erro ao atualizar token do Spotify: \(error)")
                completion(false)
            }
        }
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
