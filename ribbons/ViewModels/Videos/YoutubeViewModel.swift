//
//  YoutubeViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 13/08/25.
//

import Foundation
import GoogleSignIn
import CloudKit
import os

@MainActor
class YoutubeViewModel: ObservableObject {
    @Published var isSignedIn = false
    @Published var isVideoAuthorized: PermissionStatus
    let youtubeService = YoutubeService.shared
    let userRepository = UserRepository.shared
    private let userDefaultsKey = PermissionAccess.videoPermission
    private var userId: String?
    
    var log = Logger()
    
    init() {
        if let id = userRepository.returnUserID() {
            self.userId = id
        }
        
//        self.isVideoAuthorized = UserDefaults.standard.permissionStatus(forKey: userDefaultsKey)
        self.isVideoAuthorized = .undefined

        attemptAutoLogin()
    }
    
    func updateUserId(_ id: String) {
        self.userId = id
    }
    
    func attemptAutoLogin() {
        if let user = GIDSignIn.sharedInstance.currentUser {
            youtubeService.refreshToken(for: user)
            isSignedIn = true
        } else {
            // Capture a local reference on the main actor
            let service = youtubeService
            GIDSignIn.sharedInstance.restorePreviousSignIn { [weak self] user, error in
                // Hop back to the main actor before using @MainActor state/properties
                Task { @MainActor in
                    guard let self = self else { return }
                    if let user = user {
                        service.refreshToken(for: user)
                        self.isSignedIn = true
                    } else {
                        print("Nenhum usuário restaurado:", error?.localizedDescription ?? "desconhecido")
                        self.isSignedIn = false
                    }
                }
            }
        }
    }

    func signIn() {
        guard let rootViewController = UIApplication.shared.connectedScenes
            .compactMap({ ($0 as? UIWindowScene)?.keyWindow?.rootViewController })
            .first else {
            return
        }

        GIDSignIn.sharedInstance.signIn(
                    withPresenting: rootViewController,
                    hint: nil,
                    additionalScopes: ["https://www.googleapis.com/auth/youtube.readonly"]
                ) { [weak self] result, error in
            Task { @MainActor in
                guard let self = self else { return }
                
                if let error = error {
                    print("Erro ao fazer login:", error.localizedDescription)
                    return
                }
                
                guard let user = result?.user else {
                    print("Usuário não retornado")
                    return
                }
                
                self.youtubeService.refreshToken(for: user)
                self.isSignedIn = true
                self.updatePermissionStatus(.allowed)
            }
        }
    }
    
    func signOut() {
        GIDSignIn.sharedInstance.signOut()
        self.isSignedIn = false
        UserDefaults.standard.removeObject(forKey: "youtubeAccessToken")
        KeychainHelper.shared.delete(service: "youtube", account: "youtubeAccessToken")
        
        revokeAccess()

    }
    
    func revokeAccess() {
        GIDSignIn.sharedInstance.disconnect { error in
            Task { @MainActor in
                if let error = error {
                    print("Erro ao revogar acesso: \(error.localizedDescription)")
                } else {
                    print("Acesso revogado. Da próxima vez vai pedir permissão de novo.")
                    self.isSignedIn = false
                }
            }
        }
    }

    func logout() {
        UserDefaults.standard.removeObject(forKey: "youtubeAccessToken")
        UserDefaults.standard.removeObject(forKey: "youtubeRefreshToken")
        KeychainHelper.shared.delete(service: "youtube", account: "youtubeAccessToken")
        KeychainHelper.shared.delete(service: "youtube", account: "youtubeRefreshToken")
        
        GIDSignIn.sharedInstance.signOut()
        
        print("Usuário desconectado do YouTube e tokens removidos")
    }
    
    func updatePermissionStatus(_ status: PermissionStatus) {
        isVideoAuthorized = status
        UserDefaults.standard.setPermissionStatus(status, forKey: userDefaultsKey)
    }
}
