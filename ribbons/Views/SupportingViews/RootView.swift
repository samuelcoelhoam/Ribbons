//
//  ContentView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import SwiftUI

struct RootView: View {
    @StateObject private var authViewModel = AuthViewModel()
    
    var body: some View {
        Group {
            if authViewModel.isAuthenticated {
                VStack {
                    if let email = authViewModel.email {
                        Text("Bem-vindo, \(email)")
                    }

                    
                    Button("Sair") {
                        authViewModel.signOut()
                    }
                    .foregroundColor(.red)
                }
            } else {
                AuthScreen(authViewModel: authViewModel)
            }
        }
        .onAppear {
            authViewModel.checkAuth()
        }
    }
}
