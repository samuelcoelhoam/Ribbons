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
            if authViewModel.isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
            } else {
                if authViewModel.isAuthenticated {
                    PermissionsView()
                } else {
                    AuthScreen(authViewModel: authViewModel)
                }
            }
        }
        .animation(.easeInOut, value: (authViewModel.isAuthenticated))
        .onAppear {
            authViewModel.checkAuth()
        }
    }
}
