//
//  PhoneNumberView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/08/25.
//

import SwiftUI

struct PhoneNumberView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var phone: String = ""
    @State private var isLoading = false
    @State private var navigateToVerification = false
    @State private var showErrorAlert = false
    @StateObject var countryViewModel = CountrySelectorViewModel()
    @State private var fullPhone: String = ""
    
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
                    
                    HStack(spacing: 8) {
                        NavigationLink(destination: CountrySelectorView()
                            .environmentObject(countryViewModel)
                        ) {
                            HStack(spacing: 4) {
                                Text(countryViewModel.selectedCountry?.flag ?? "🌍")
                                    .font(.archivo(22, weight: .medium))
                                
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .foregroundStyle(.white)
                            )
                        }
                        
                        HStack(spacing: 4) {
                            Text(countryViewModel.selectedCountry?.dial_code ?? "+")
                                .font(.archivo(16, weight: .medium))
                                .foregroundColor(.secondaryText)
                            
                            TextField("11 98765-4321",
                                      text: Binding(
                                        get: {
                                            phone
                                        },
                                        set: { newValue in
                                            // Permite apenas dígitos no número
                                            phone = newValue.filter { "0123456789".contains($0) }
                                        })
                            )
                            .keyboardType(.phonePad)
                            .textContentType(.telephoneNumber)
                            .font(.archivo(16, weight: .medium))
                            .foregroundStyle(.terciaryText)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .foregroundStyle(.white)
                        )
                    }
                }
                .padding(.horizontal, 32)
                
                Spacer()
                
                // Botão "Next"
                Button(action: {
                    fullPhone = (countryViewModel.selectedCountry?.dial_code ?? "+") + phone
                    isLoading = true
                    
                    authViewModel.sendCode(to: fullPhone) { success in
                        isLoading = false
                        if success {
                            navigateToVerification = true
                        } else {
                            showErrorAlert = true
                        }
                    }
                }) {
                    Text("Next")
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
            .onAppear {
                requestNotificationPermission()
            }
            .background {
                Image(.backgroundStandard)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }
            .navigationBarBackButtonHidden(true)
            .navigationDestination(isPresented: $navigateToVerification) {
                VerificationCodeView(phoneNumber: fullPhone)
            }
            .alert("Error", isPresented: $showErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Unable to save your phone number. Please try again.")
            }
        }
    }
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            if settings.authorizationStatus != .authorized {
                UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
                    if let error = error {
                        print("Erro ao solicitar permissão: \(error.localizedDescription)")
                    } else {
                        if granted {
                            DispatchQueue.main.async {
                                UIApplication.shared.registerForRemoteNotifications()
                            }
                        } else {
                            print("Permissão de notificações não concedida")
                        }
                    }
                }
            } else {
                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                }
            }
        }
    }
}
