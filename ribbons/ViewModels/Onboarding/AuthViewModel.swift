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
    @Published var isLoading = true
    private var isSigningIn = false

    @Published var userId: String?
    @Published var email: String?
        
    private let cloudKitService = CloudKitService.shared
    private let signInService = AppleSignInService()
    
    func checkAuth() {
        signInService.checkExistingAccount { [weak self] existingUserId in
            guard let self = self else { return }
            
            if let id = existingUserId {
                // Lê o email salvo no Keychain
                var savedEmail: String? = nil
                if let emailData = KeychainHelper.shared.read(service: "appleSignIn", account: "email"),
                   let emailString = String(data: emailData, encoding: .utf8) {
                    savedEmail = emailString
                    self.email = emailString
                }
                
                self.userId = id
                self.syncWithCloudKit(userId: id, email: savedEmail) // Passa o email aqui
                self.isAuthenticated = true
            } else {
                self.isAuthenticated = false
            }
            
            self.isLoading = false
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
            syncWithCloudKit(userId: userId, email: email)
            if let emailData = email.data(using: .utf8) {
                KeychainHelper.shared.save(emailData, service: "appleSignIn", account: "email")
            }
        }
        
        // Atualiza dados do ViewModel
        self.userId = userId
        self.isAuthenticated = true
        self.isSigningIn = false
    }
    
    func syncWithCloudKit(userId: String, email: String?) {
        cloudKitService.fetchUser(userId: userId) { [weak self] record in
            if record == nil {
                self?.cloudKitService.saveUser(userId: userId, email: email) { result in
                    switch result {
                    case .success():
                        print("Usuário salvo no CloudKit")
                    case .failure(let error):
                        print("Erro ao salvar no CloudKit: \(error)")
                    }
                }
            } else {
                print("Usuário já existe no CloudKit")
            }
        }
    }
    
    func signOut() {
        KeychainHelper.shared.delete(service: "appleSignIn", account: "userId")
        isAuthenticated = false
        userId = nil
    }
}
