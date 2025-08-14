//
//  AppleSignInService.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 13/08/25.
//


import Foundation
import AuthenticationServices

final class AppleSignInService: NSObject {
    
    private var onSignInCompletion: ((Result<String, Error>) -> Void)?
    
    func signIn(completion: @escaping (Result<String, Error>) -> Void) {
        self.onSignInCompletion = completion
        
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.email]
        
        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        controller.performRequests()
    }
    
    func checkExistingAccount(completion: @escaping (String?) -> Void) {
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        
        if let userIdData = KeychainHelper.shared.read(service: "appleSignIn", account: "userId"),
           let userId = String(data: userIdData, encoding: .utf8) {
            
            appleIDProvider.getCredentialState(forUserID: userId) { state, _ in
                DispatchQueue.main.async {
                    completion(state == .authorized ? userId : nil)
                }
            }
        } else {
            completion(nil)
        }
    }
}

extension AppleSignInService: ASAuthorizationControllerDelegate {
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        if let credential = authorization.credential as? ASAuthorizationAppleIDCredential {
            let userId = credential.user
            
            if let data = userId.data(using: .utf8) {
                KeychainHelper.shared.save(data, service: "appleSignIn", account: "userId")
            }
            onSignInCompletion?(.success(userId))
        }
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        onSignInCompletion?(.failure(error))
    }
}

extension AppleSignInService: ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        // Pega a cena ativa em primeiro plano
        return UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first(where: { $0.activationState == .foregroundActive })?
            .windows
            .first(where: { $0.isKeyWindow }) ?? UIWindow()
    }
}
