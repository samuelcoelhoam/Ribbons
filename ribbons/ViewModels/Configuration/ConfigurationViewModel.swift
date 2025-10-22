//
//  ConfigurationViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 13/09/25.
//

import Foundation
import UIKit
import AuthenticationServices
import GoogleSignIn

@MainActor
class ConfigurationViewModel: ObservableObject {
    
    @Published var isDeletingData = false
    @Published var isDeletingAccount = false
    
    @Published var showDisconnectAlert: Service? = nil
    @Published var showYouTubeWebView = false
    @Published var showConnectionScreen: Service? = nil
    
    var permissionsManager = PermissionsManager()
    
    var isDeleting: Bool {
        isDeletingData || isDeletingAccount
    }
    
    
    func handleDisconnect(service: Service) {
        DispatchQueue.main.async {
            self.showDisconnectAlert = service
        }
    }
    

    func confirmDisconnect(_ service: Service) {
        switch service {
        case .appleMusic:
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.permissionsManager.deleteService(service: service)
            }
        case .youtube:
            showYouTubeWebView = true
            permissionsManager.deleteService(service: service)
        default:
            permissionsManager.deleteService(service: service)
        }
    }
    
    func logout() {
        KeychainHelper.shared.clearAll()
        UserRepository.shared.currentUser = nil
        
        let provider = ASAuthorizationAppleIDProvider()
        if let userID = KeychainHelper.shared.read(service: "appleSignIn", account: "userId"),
           let id = String(data: userID, encoding: .utf8) {
            provider.getCredentialState(forUserID: id) { state, _ in
                if state == .authorized {
                    KeychainHelper.shared.delete(service: "appleSignIn", account: "userId")
                }
            }
        }
    }
    
    func deleteData() {
        UserRepository.shared.deleteAllMyData { result in
            print(result)
        }
    }
    
    func revokeAccess() {
        GIDSignIn.sharedInstance.disconnect { error in
            if let error = error {
                print("Erro ao revogar acesso: \(error.localizedDescription)")
            } else {
                print("Acesso revogado. Da próxima vez vai pedir permissão de novo.")
            }
        }
    }

}
