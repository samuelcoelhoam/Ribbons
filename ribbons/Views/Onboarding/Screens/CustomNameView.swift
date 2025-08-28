//
//  CustomNameView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/08/25.
//

import SwiftUI

struct CustomNameView: View {
    @ObservedObject var authViewModel: AuthViewModel
    @State private var name: String = ""
    @State private var isLoading = false
    @State private var navigateToPhoto = false
    @State private var showErrorAlert = false
    
    var body: some View {
        NavigationStack {
            
            VStack(spacing: 52) {
                
                // Título
                VStack(spacing: 8) {
                    Text("What's your name?")
                        .font(.rowdies(34, weight: .bold))
                        .foregroundColor(.primaryText)
                    Text("Feel free to use your nickname")
                        .font(.archivo(14, weight: .medium))
                        .foregroundColor(.terciaryText)
                }
                .multilineTextAlignment(.center)
                .padding(.top, 74)
                
                // Campo de texto
                VStack(alignment: .leading, spacing: 6) {
                    Text("Nickname")
                        .font(.archivo(16, weight: .medium))

                        .foregroundColor(.secondaryText)
                    
                    TextField("Sam", text: $name)
                        .font(.archivo(16, weight: .medium))
                        .foregroundStyle(.terciaryText)
                        .padding(12)
                        .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .foregroundStyle(.white)
                            )
                }
                .padding(.horizontal, 32)
                
                Spacer()
                
                // Botão "Next"
                Button(action: {
                    isLoading = true
                    authViewModel.saveUsernameToDefault(name: name)
                    authViewModel.saveNameAndProceed(name) { success in
                        isLoading = false
                        if success {
                            navigateToPhoto = true
                        } else {
                            showErrorAlert = true
                        }
                    }
                }) {
                    Text(isLoading ? "Saving..." : "Next")
                        .font(.archivo(18, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(name.isEmpty || isLoading ? Color.gray.opacity(0.5) : Color.white)
                        .foregroundColor(name.isEmpty || isLoading ? Color.white : .primaryText)
                        .cornerRadius(20)
                        .padding(.horizontal, 24)
                }
                .disabled(name.isEmpty || isLoading)
                .padding(.bottom)
            }
            
            .background {
                Image(.backgroundStandard)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }
            .navigationBarBackButtonHidden(true)
            .navigationDestination(isPresented: $navigateToPhoto) {
                CustomProfilePicView(authViewModel: authViewModel)
            }
            .alert("Error", isPresented: $showErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Unable to save your name. Please try again.")
            }
            
            
        }
    }
}

#Preview {
    NavigationView {
        CustomNameView(authViewModel: AuthViewModel())
    }
}
