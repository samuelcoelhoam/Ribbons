//
//  ProfileSetupView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/08/25.
//

import SwiftUI

struct ProfileSetupView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        Group {
            if authViewModel.isAuthenticated {
                PhoneNumberView()
            } else {
                AuthView()
            }
        }
        .animation(.easeInOut, value: (authViewModel.isAuthenticated))
        .onAppear {
            authViewModel.checkAuth()
        }
    }
}

