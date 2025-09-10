//
//  SuccessfulConnectionView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 20/08/25.
//

import SwiftUI

struct SuccessfulConnectionView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var casualViewModel: CasualViewModel
    @EnvironmentObject var backgroundService: BackgroundSyncService
    @EnvironmentObject var userRepo: UserRepository
    @State private var shouldNavigate = false
    
    var body: some View {
        
        ZStack {
            Image(.backgroundStandard)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            Text("Apps connected successfully!")
                .font(.rowdies(34, weight: .bold))
                .foregroundColor(.primaryText)
                .multilineTextAlignment(.center)
        }
        .onAppear {
            casualViewModel.allowPermissions()
            Task {
                await backgroundService.addFromAPIS()
                shouldNavigate = true
            }
            
        }
        .navigationDestination(isPresented: $shouldNavigate) {
            AddFriendsView()
        }
    }
}

