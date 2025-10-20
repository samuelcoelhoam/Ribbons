//
//  VerificationCodeView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 09/09/25.
//

import SwiftUI

struct VerificationCodeView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    let phoneNumber: String
    
    @State private var code: String = ""
    @State private var isLoading = false
    @State private var showErrorAlert = false
    @State private var navigateToName = false
    @State private var invalidCode = false
    @FocusState private var isTextFieldFocused: Bool
    
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 34) {
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundColor(.primaryText)
                            .padding(12)
                            .background(Circle().fill(Color.ourWhite))
                            .shadow(radius: 2)
                    }
                    Spacer()
                }
                .padding(.top,24)
                .padding(.horizontal,24)
                
                
                // Título
                VStack(spacing: 52) {
                    
                    VStack(spacing: 8) {
                        Text("Type the code we sent")
                            .font(.rowdies(34, weight: .bold))
                            .foregroundColor(.primaryText)
                            .multilineTextAlignment(.center)
                        
                        (
                            Text("Code sent to ")
                                .font(.archivo(14, weight: .medium))
                                .foregroundColor(.terciaryText)
                            + Text(phoneNumber)
                                .font(.archivo(14, weight: .medium))
                                .foregroundColor(.accentColor)
                        )
                        .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 8)
                    
                    // Campo de código
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Code")
                            .font(.archivo(16, weight: .medium))
                            .foregroundColor(.secondaryText)
                        
                        ZStack {
                            TextField("", text: $code)
                                .keyboardType(.numberPad)
                                .textContentType(.oneTimeCode)
                                .foregroundColor(.clear)
                                .accentColor(.clear)
                                .focused($isTextFieldFocused)
                                .frame(width: 1, height: 1)
                                .opacity(0.01)
                            HStack(spacing: 12) {
                                ForEach(0..<6, id: \.self) { index in
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(Color.ourWhite.opacity(code.count > index ? 1 : 0.6))
                                            .frame(width: 48, height: 48)
                                        
                                        Text(code.count > index ? String(code[code.index(code.startIndex, offsetBy: index)]) : "")
                                            .font(.archivo(20, weight: .medium))
                                            .foregroundColor(.primaryText)
                                    }
                                }
                            }
                            .contentShape(Rectangle()) // permite clique em todo o HStack
                            .onTapGesture {
                                isTextFieldFocused = true // abre o teclado
                            }
                        }
                        if invalidCode {
                            Text("Invalid code")
                                .font(.archivo(12, weight: .medium))
                                .foregroundColor(.accentColor)
                        } else {
                            Button(action: {
                                print("entrou")
                            }) {
                                
                                Text("Resend code")
                                    .font(.archivo(12, weight: .medium))
                                    .foregroundColor(.primaryText)
                            }
                        }
                        
                        
                    }
                    .padding(.horizontal, 32)
                    
                    Spacer()
                    
                }
            }
            .background {
                Image(.backgroundStandard)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }
            .onChange(of: code) { oldValue, newValue in
                let filtered = newValue.filter { $0.isNumber }
                code = String(filtered.prefix(6))
                
                if code.count == 6 {
                    isLoading = true
                    authViewModel.verifyCode(code) { success in
                        isLoading = false
                        if success {
                            authViewModel.savePhoneNumberAndProceed(phoneNumber) { ok in
                                navigateToName = ok
                            }
                        } else {
                            invalidCode = true
                        }
                    }
                }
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
