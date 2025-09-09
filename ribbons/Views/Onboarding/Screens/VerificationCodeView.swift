//
//  VerificationCodeView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 09/09/25.
//

import SwiftUI

struct VerificationCodeView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    let phoneNumber: String
    
    @State private var code: String = ""
    @State private var isLoading = false
    @State private var showErrorAlert = false
    @State private var navigateToName = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 52) {
                
                // Título
                VStack(spacing: 8) {
                    Text("Enter the code")
                        .font(.rowdies(34, weight: .bold))
                        .foregroundColor(.primaryText)
                    Text("We sent a verification code to \(phoneNumber)")
                        .font(.archivo(14, weight: .medium))
                        .foregroundColor(.terciaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                .padding(.top, 74)
                
                // Campo de código
                VStack(alignment: .leading, spacing: 6) {
                    Text("Verification code")
                        .font(.archivo(16, weight: .medium))
                        .foregroundColor(.secondaryText)
                    
                    TextField("123456",
                              text: Binding(
                                get: { code },
                                set: { newValue in
                                    // Permite apenas dígitos e até 6 caracteres
                                    code = newValue.filter { "0123456789".contains($0) }
                                        .prefix(6)
                                        .description
                                })
                    )
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .multilineTextAlignment(.center)
                    .font(.archivo(20, weight: .medium))
                    .foregroundStyle(.terciaryText)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .foregroundStyle(.white)
                    )
                    .padding(.horizontal, 32)
                }
                
                Spacer()
                
                // Botão "Confirm"
                Button(action: {
                    isLoading = true
//                    authViewModel.verifyCode(code, for: phoneNumber) { success in
//                        isLoading = false
//                        if success {
//                            navigateToName = true
//                        } else {
//                            showErrorAlert = true
//                        }
//                    }
                }) {
                    Text(isLoading ? "Verifying..." : "Confirm")
                        .font(.archivo(18, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(code.count < 6 || isLoading ? Color.gray.opacity(0.5) : Color.white)
                        .foregroundColor(code.count < 6 || isLoading ? Color.white : .primaryText)
                        .cornerRadius(20)
                        .padding(.horizontal, 24)
                }
                .disabled(code.count < 6 || isLoading)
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
                CustomNameView()
            }
            .alert("Invalid Code", isPresented: $showErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("The verification code you entered is incorrect. Please try again.")
            }
        }
    }
}
