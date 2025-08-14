//
//  GameViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 13/08/25.
//


//
//  GameViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 08/08/25.
//

import SwiftUI
import AuthenticationServices

@MainActor
class AuthenticationViewModel: ObservableObject {
    
    func handleAuthorization(_ authResults: ASAuthorization) {
        if let appleIDCredential = authResults.credential as? ASAuthorizationAppleIDCredential {
            let userId = appleIDCredential.user
            let email = appleIDCredential.email
            _ = appleIDCredential.identityToken
            _ = appleIDCredential.authorizationCode
            
            print("User ID: \(userId)")
            print("Email: \(email ?? "Não informado")")
        }
    }
    func checkExistingAccount() {
        let requests = [ASAuthorizationAppleIDProvider().createRequest(),
                        ASAuthorizationPasswordProvider().createRequest()]
        
        let controller = ASAuthorizationController(authorizationRequests: requests)
        controller.performRequests()
    }
}
