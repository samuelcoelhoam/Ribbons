//
//  AuthenticationScreen.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 13/08/25.
//

import SwiftUI
import AuthenticationServices

struct AuthenticationScreen: View {
    @StateObject private var authenticationViewModel = AuthenticationViewModel()

    var body: some View {
        SignInWithAppleButton(.signIn) { request in
            /// Configura a requisição
            request.requestedScopes = [.email]
        } onCompletion: { result in
            switch result {
            case .success(let authResults):
                authenticationViewModel.handleAuthorization(authResults)
            case .failure(let error):
                print("Erro: \(error.localizedDescription)")
            }
        }
        .signInWithAppleButtonStyle(.black) 
        .frame(height: 45)
        .cornerRadius(8)
        .padding()
    }
}

#Preview {
    AuthenticationScreen()
}
