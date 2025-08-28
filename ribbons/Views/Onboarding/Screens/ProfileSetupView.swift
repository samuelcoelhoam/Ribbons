//
//  ProfileSetupView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/08/25.
//

import SwiftUI

struct ProfileSetupView: View {
    @ObservedObject var authViewModel: AuthViewModel
    
    var body: some View {
        Group {
            if authViewModel.isAuthenticated {
                PhoneNumberView(authViewModel: authViewModel)
            } else {
                AuthView(authViewModel: authViewModel)
            }
        }
        .animation(.easeInOut, value: (authViewModel.isAuthenticated))
        .onAppear {
            authViewModel.checkAuth()
        }
    }
}

