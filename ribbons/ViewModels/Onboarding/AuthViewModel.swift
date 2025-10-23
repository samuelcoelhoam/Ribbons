//
//  GameViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 13/08/25.
//

import SwiftUI
import AuthenticationServices
import AVFoundation
import CloudKit
import FirebaseAuth
@MainActor
final class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isLoading = true
    @Published var hasUserRecord = UserDefaults.standard.bool(forKey: "hasUserRecord")
    @Published var hasAllowedPermissions = false
    @Published var wasInvitedByFriend = false
    @Published var didFinishPermissions = false
    @Published var currentUserRecordID: CKRecord.ID? = nil
    @Published var verificationID: String?
    @Published var musicViewModel = MusicViewModel()
    @Published var gameViewModel = GameViewModel()
    @Published var showSteamSheet = false
    @Published var bookViewModel = HardcoverAPIViewModel()
    @Published var showHardcoverSheet = false
    @Published var videoViewModel = YoutubeViewModel()
    
    private let database = CKContainer.default().publicCloudDatabase
    
    
    
    var hasProfile: Bool {
        return isAuthenticated && hasUserRecord
    }
    
    private var isSigningIn = false
    
    @Published var userId: String?
    @Published var email: String?
    
    private let cloudKitService = CloudKitService.shared
    private let signInService = AppleSignInService()
    
    init() {
        checkAuth()
    }
    
    func conectaPlataformas(service: Service) async {
        if service == .appleMusic {
            await musicViewModel.requestAppleMusicAuthorization()
        } else if service == .steam {
            showSteamSheet = true
        } else if service == .hardcover {
            showHardcoverSheet = true
        } else {
            videoViewModel.signIn()
        }
    }
    
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            if settings.authorizationStatus != .authorized {
                UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
                    if let error = error {
                        print("Erro ao solicitar permissão: \(error.localizedDescription)")
                    } else {
                        if granted {
                            DispatchQueue.main.async {
                                UIApplication.shared.registerForRemoteNotifications()
                            }
                        } else {
                            print("Permissão de notificações não concedida")
                        }
                    }
                }
            } else {
                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                }
            }
        }
    }
    
    func checkProfile() -> Bool{
        if isAuthenticated && hasUserRecord {
            return true
        } else {
            return false
        }
    }
    
    func checkLoginStatus() {
        checkAuth()
        checkUserRecordStatus()
    }
    
    func saveRecordStatus(status: Bool) {
        hasUserRecord = status
        UserDefaults.standard.set(status, forKey: "hasUserRecord")
    }
    
    func checkUserRecordStatus() {
        hasUserRecord = UserDefaults.standard.bool(forKey: "hasUserRecord")
    }
    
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
                syncWithCloudKit(userId: id, email: savedEmail ?? "") { [weak self] success in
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
        syncWithCloudKit(userId: userId, email: email ?? "") { [weak self] success in
            guard let self = self else { return }
            self.userId = userId
            self.email = email
            self.isAuthenticated = success
            self.isSigningIn = false
        }
    }
    
    func syncWithCloudKit(userId: String, email: String, completion: @escaping (Bool) -> Void) {
        
        CloudKitService.shared.fetch(
            recordType: "User",
            predicate: NSPredicate(format: "userId == %@", userId)
        ) { result in
            switch result {
            case .success(let records):
                if records.isEmpty {
                    // Usuário não existe, salvar com recordID = userId
                    let publicRecordID = CKRecord.ID(recordName: userId)
                    let publicRecord = CKRecord(recordType: "User", recordID: publicRecordID)
                    publicRecord["userId"] = userId as CKRecordValue
                    if !email.isEmpty {
                        publicRecord["email"] = email as CKRecordValue
                    }
                    CloudKitService.shared.save(record: publicRecord, in: CloudKitService.shared.publicDB) { publicResult in
                                        switch publicResult {
                                        case .success:

                                            let privateRecordID = CKRecord.ID(recordName: userId)
                                            let privateRecord = CKRecord(recordType: "User", recordID: privateRecordID)
                                            privateRecord["userId"] = userId as CKRecordValue
                                            if !email.isEmpty {
                                                privateRecord["email"] = email as CKRecordValue
                                            }

                                            CloudKitService.shared.save(record: privateRecord, in: CloudKitService.shared.privateDB) { privateResult in
                                                switch privateResult {
                                                case .success:
                                                    print("✅ Usuário salvo no banco privado também")
                                                    completion(true)
                                                case .failure(let error):
                                                    print("⚠️ Erro ao salvar no CloudKit (privado): \(error)")
                                                    completion(false)
                                                }
                                            }

                                        case .failure(let error):
                                            print("⚠️ Erro ao salvar no CloudKit (público): \(error)")
                                            completion(false)
                                        }
                                    }
                    
                    
                } else {
                    // Usuário já existe
                    print("Usuário já existe no CloudKit")
                    completion(true)
                }
            case .failure(let error):
                print("Erro ao buscar usuário: \(error)")
                completion(false)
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
    
    func savePhoneNumberAndProceed(_ phone: String, completion: @escaping (Bool) -> Void) {
        updatePhoneNumber(phone: phone) { success in
            completion(success)
        }
    }
    
    func updateUserName(name: String?, completion: @escaping (Bool) -> Void) {
        guard let userId = self.userId else {
            completion(false)
            return
        }
        
        let recordID = CKRecord.ID(recordName: userId)
        
        CloudKitService.shared.update(recordID: recordID, modify: { record in
            if let name = name {
                record["name"] = name as CKRecordValue
            }
        }) { result in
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
        
        let recordID = CKRecord.ID(recordName: userId)
        
        CloudKitService.shared.update(recordID: recordID, modify: { record in
            if let profilePic = profilePic {
                // 1. Criar um arquivo temporário
                let tempDir = FileManager.default.temporaryDirectory
                let fileURL = tempDir.appendingPathComponent(UUID().uuidString + ".jpg") // ou ".png"
                
                do {
                    try profilePic.write(to: fileURL)
                    let asset = CKAsset(fileURL: fileURL)
                    record["profilePic"] = asset
                } catch {
                    print("Erro ao salvar arquivo temporário para o profilePic: \(error)")
                }
            }
        }) { result in
            switch result {
            case .success:
                print("Foto de perfil atualizada com sucesso!")
                completion(true)
            case .failure(let error):
                print("Erro ao atualizar foto de perfil: \(error)")
                completion(false)
            }
        }
    }
    
    func updatePhoneNumber(phone: String?, completion: @escaping (Bool) -> Void) {
        guard let userId = self.userId else {
            completion(false)
            return
        }
        
        let recordID = CKRecord.ID(recordName: userId)
        
        CloudKitService.shared.update(recordID: recordID, modify: { record in
            if let phoneNumber = phone {
                record["phoneNumber"] = phoneNumber as CKRecordValue
            }
        }) { result in
            switch result {
            case .success:
                print("Número de celular atualizado com sucesso!")
                completion(true)
            case .failure(let error):
                print("Erro ao atualizar número de celular: \(error)")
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
    
    func sendCode(to phoneNumber: String, completion: @escaping (Bool) -> Void) {
        //        Auth.auth().settings?.isAppVerificationDisabledForTesting = true
        
        var formattedNumber = phoneNumber
        if !formattedNumber.hasPrefix("+") {
            formattedNumber = "+" + formattedNumber
        }
        formattedNumber = formattedNumber.filter { $0.isNumber || $0 == "+" }
        
        print("Tentando enviar SMS para: \(formattedNumber)")
        
        PhoneAuthProvider.provider().verifyPhoneNumber(formattedNumber, uiDelegate: nil) { verificationID, error in
            if let error = error {
                print("Erro ao enviar código: \(error.localizedDescription)")
                completion(false)
                return
            }
            self.verificationID = verificationID
            completion(true)
        }
    }
    
    // Verifica código
    func verifyCode(_ code: String, completion: @escaping (Bool) -> Void) {
        guard let verificationID = verificationID else {
            completion(false)
            return
        }
        
        let credential = PhoneAuthProvider.provider().credential(
            withVerificationID: verificationID,
            verificationCode: code
        )
        
        Auth.auth().signIn(with: credential) { result, error in
            if let error = error {
                print("Erro ao verificar código: \(error.localizedDescription)")
                completion(false)
                return
            }
            self.isAuthenticated = true
            completion(true)
        }
    }
}
