//
//  GameViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 13/08/25.
//

import SwiftUI
import AuthenticationServices
import AVFoundation

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isLoading = true
    @Published var hasUserRecord = false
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
                syncWithCloudKit(userId: id, email: savedEmail) { [weak self] success in
                    guard let self = self else { return }
                    self.isAuthenticated = true
                    self.isLoading = false

                }
            } else {
                self.isAuthenticated = false
                self.isLoading = false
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
        let email = credential.email
        if let email = email,
           let emailData = email.data(using: .utf8) {
            KeychainHelper.shared.save(emailData, service: "appleSignIn", account: "email")
        }
        
        // Agora só marca autenticado depois do CloudKit
        syncWithCloudKit(userId: userId, email: email) { [weak self] success in
            guard let self = self else { return }
            self.userId = userId
            self.email = email
            self.isAuthenticated = success
            self.isSigningIn = false
        }
    }
    
    func syncWithCloudKit(userId: String, email: String?, completion: @escaping (Bool) -> Void) {
        cloudKitService.fetchUser(userId: userId) { [weak self] record in
            if record == nil {
                self?.cloudKitService.saveUser(userId: userId, email: email) { result in
                    switch result {
                    case .success:
                        print("Usuário salvo no CloudKit")
                        completion(true)
                    case .failure(let error):
                        print("Erro ao salvar no CloudKit: \(error)")
                        completion(false)
                    }
                }
            } else {
                print("Usuário já existe no CloudKit")
                completion(true)
            }
        }
    }
    
    func saveNameAndProceed(_ name: String, completion: @escaping (Bool) -> Void) {
        updateUserName(name: name) { success in
            completion(success)
        }
    }
    
    func saveProfilePicAndProceed(_ profilePic: Data, completion: @escaping (Bool) -> Void) {
        updateUserProfilePic(profilePic: profilePic) { success in
            completion(success)
        }
    }
    
    func updateUserName(name: String?, completion: @escaping (Bool) -> Void) {
        guard let userId = self.userId else {
            completion(false)
            return
        }
        
        cloudKitService.updateUserName(userId: userId, name: name) { result in
            switch result {
            case .success:
                print("Nome atualizado com sucesso!")
                completion(true)
            case .failure(let error):
                print("Erro ao atualizar nome: \(error)")
                completion(false)
            }
        }
    }
    
    func updateUserProfilePic(profilePic: Data?, completion: @escaping (Bool) -> Void) {
        guard let userId = self.userId else {
            completion(false)
            return
        }
        
        cloudKitService.updateUserPhoto(userId: userId, profilePic: profilePic) { result in
            switch result {
            case .success:
                print("Foto atualizada com sucesso!")
                completion(true)
            case .failure(let error):
                print("Erro ao atualizar foto: \(error)")
                completion(false)
            }
        }
    }
    
    func signOut() {
        KeychainHelper.shared.delete(service: "appleSignIn", account: "userId")
        isAuthenticated = false
        userId = nil
    }
    
    func requestCameraPermission(completion: @escaping (Bool) -> Void) {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            completion(true)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    completion(granted)
                }
            }
        case .denied, .restricted:
            completion(false)
        @unknown default:
            completion(false)
        }
    }
}
