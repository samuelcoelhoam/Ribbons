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
    private var isSigningIn = false
    
    private let signInService = AppleSignInService()
    
    func checkAuth() {
        // Apenas verifica se há conta salva
        signInService.checkExistingAccount { [weak self] existingUserId in
            guard let self = self else { return }
            if let id = existingUserId {
                self.userId = id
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
        
        if let data = userId.data(using: .utf8) {
            KeychainHelper.shared.save(data, service: "appleSignIn", account: "userId")
        }
        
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
