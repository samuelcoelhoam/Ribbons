//
//  GameViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 13/08/25.
//

import SwiftUI
import AuthenticationServices

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var userId: String?
    @Published var email: String?

    private var isSigningIn = false
    
    private let signInService = AppleSignInService()
    
    func checkAuth() {
        signInService.checkExistingAccount { [weak self] existingUserId in
            guard let self = self else { return }
            
            if let id = existingUserId {
                self.userId = id
                
                if let emailData = KeychainHelper.shared.read(service: "appleSignIn", account: "email"),
                   let savedEmail = String(data: emailData, encoding: .utf8) {
                    self.email = savedEmail
                }
                
                self.isAuthenticated = true
            } else {
                self.isAuthenticated = false
            }
        }
    }
    
    func handleAppleCredential(_ credential: ASAuthorizationAppleIDCredential) {
        guard !isSigningIn else { return }
        isSigningIn = true
        
        let userId = credential.user
        
        // Salva o ID no Keychain
        if let data = userId.data(using: .utf8) {
            KeychainHelper.shared.save(data, service: "appleSignIn", account: "userId")
        }
        
        // Captura o e-mail, se disponível
        if let email = credential.email {
            if let emailData = email.data(using: .utf8) {
                KeychainHelper.shared.save(emailData, service: "appleSignIn", account: "email")
            }
        }
        
        // Atualiza dados do ViewModel
        self.userId = userId
        self.isAuthenticated = true
        self.isSigningIn = false
    }
    
    func signOut() {
        KeychainHelper.shared.delete(service: "appleSignIn", account: "userId")
        isAuthenticated = false
        userId = nil
    }
}
