//
//  FriendsView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import SwiftUI

struct AcceptFriendView: View {
    @ObservedObject var authViewModel: AuthViewModel
    @ObservedObject var exploreViewModel: ExploreViewModel
    
    @State private var navigateToPermissions = false
    @State private var navigateToExplore = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("🎉 Você foi convidado por um amigo!")
                    .font(.title2)
                    .multilineTextAlignment(.center)
                    .padding()
                
                Button("Continuar") {
                    if authViewModel.hasAllowedPermissions {
                        navigateToExplore = true
                    } else {
                        navigateToPermissions = true
                    }
                }
                .buttonStyle(.borderedProminent)
                .padding()

                .navigationDestination(isPresented: $navigateToExplore) {
                    ExploreView(exploreViewModel: exploreViewModel)
                }
                
                .navigationDestination(isPresented: $navigateToPermissions) {
                    PermissionsView(authViewModel: authViewModel)
                }
                
            }
            .navigationTitle("Convite")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
