//
//  SuccessfulConnectionView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 20/08/25.
//

import SwiftUI

struct SuccessfulConnectionView: View {
    @ObservedObject var authViewModel: AuthViewModel
    @ObservedObject var exploreViewModel: ExploreViewModel
    @State private var shouldNavigate = false
    
    
    var body: some View {
        ZStack {
            Image(.backgroundStandard)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            Text("Apps connected successfull!")
                .font(.rowdies(34, weight: .bold))
                .foregroundColor(.primaryText)
                .multilineTextAlignment(.center)
            
            
        }.onAppear {
            authViewModel.allowPermissions()
            
            Task {
                await exploreViewModel.fetchAllAPIsInformations()
            }
        }
        .navigationDestination(isPresented: $shouldNavigate) {
            AddFriendsView(
                
            )
        }
        .onChange(of: exploreViewModel.isLoading) {oldValue, newValue in
            if newValue == false {
                shouldNavigate = true
            }
        }
    }
}

