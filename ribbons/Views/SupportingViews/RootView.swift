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
        CountrySelectorView()
//        Group {
//            if authViewModel.isLoading {
//                ProgressView()
//                    .progressViewStyle(CircularProgressViewStyle())
//            } else {
//                if authViewModel.hasUserRecord {
//                    PermissionsView(authViewModel: authViewModel)
//                } else {
//                    ProfileSetupView(authViewModel: authViewModel)
//                }
//            }
//        }
//        .animation(.easeInOut, value: (authViewModel.hasUserRecord))
//        .animation(.easeIn, value: (!authViewModel.isLoading))
//        .onAppear {
//            authViewModel.checkAuth()
//        }
    }
}
