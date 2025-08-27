//
//  PhoneNumberView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/08/25.
//

import SwiftUI

struct PhoneNumberView: View {
    @ObservedObject var authViewModel: AuthViewModel
    @State private var phone: String = ""
    @State private var isLoading = false
    @State private var navigateToName = false
    @State private var showErrorAlert = false
    
    var body: some View {
        NavigationStack {
            
            VStack(spacing: 52) {
                
                // Título
                VStack(spacing: 8) {
                    Text("What's your number?")
                        .font(.rowdies(34, weight: .bold))
                        .foregroundColor(.primaryText)
                    Text("You will receive a verification code")
                        .font(.archivo(14, weight: .medium))
                        .foregroundColor(.terciaryText)
                }
                .multilineTextAlignment(.center)
                .padding(.top, 74)
                
                // Campo de texto
                VStack(alignment: .leading, spacing: 6) {
                    Text("Phone number")
                        .font(.archivo(16, weight: .medium))
                        .foregroundColor(.secondaryText)
                    
                    TextField("+55 11 98765-4321", text: $phone)
                        .keyboardType(.phonePad)
                        .textContentType(.telephoneNumber)
                        .font(.archivo(16, weight: .medium))
                        .foregroundStyle(.terciaryText)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .foregroundStyle(.white)
                        )
                        .onChange(of: phone) { oldValue, newValue in
                            let filtered = newValue.filter { "0123456789+".contains($0) }
                            if filtered != newValue {
                                phone = filtered
                            }
                        }
                }
                .padding(.horizontal, 32)
                
                Spacer()
                
                // Botão "Next"
                Button(action: {
                    isLoading = true
                    authViewModel.savePhoneNumberAndProceed(phone) { success in
                        isLoading = false
                        if success {
                            navigateToName = true
                        } else {
                            showErrorAlert = true
                        }
                    }
                }) {
                    Text(isLoading ? "Saving..." : "Next")
                        .font(.archivo(18, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(phone.isEmpty || isLoading ? Color.gray.opacity(0.5) : Color.white)
                        .foregroundColor(phone.isEmpty || isLoading ? Color.white : .primaryText)
                        .cornerRadius(20)
                        .padding(.horizontal, 24)
                }
                .disabled(phone.isEmpty || isLoading)
                .padding(.bottom)
            }
            
            .background {
                Image(.backgroundStandard)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }
            .navigationBarBackButtonHidden(true)
            .navigationDestination(isPresented: $navigateToName) {
                CustomNameView(authViewModel: authViewModel)
            }
            .alert("Error", isPresented: $showErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Unable to save your phone number. Please try again.")
            }
        }
    }
}

#Preview {
    NavigationView {
        PhoneNumberView(authViewModel: AuthViewModel())
    }
}
