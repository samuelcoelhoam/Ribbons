//
//  GameViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 13/08/25.
//

import SwiftUI
import AuthenticationServices

struct AuthScreen: View {
    @ObservedObject var authViewModel: AuthViewModel
    
    var body: some View {
        VStack {
            Spacer()
            SignInWithAppleButton(.signIn) { request in
                // Prepara a requisição
                request.requestedScopes = [.email]
            } onCompletion: { result in
                // Trata o resultado da Apple e salva no modelo
                switch result {
                case .success(let auth):
                    if let credential = auth.credential as? ASAuthorizationAppleIDCredential {
                        authViewModel.handleAppleCredential(credential)
                    }
                case .failure(let error):
                    print("Erro no Sign in with Apple: \(error)")
                }
            }
            .signInWithAppleButtonStyle(.white)
            .frame(height: 50)
            .padding()
        }
    }
}
