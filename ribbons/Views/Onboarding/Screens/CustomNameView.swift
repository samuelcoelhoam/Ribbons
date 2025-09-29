//
//  CustomNameView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 15/08/25.
//

import SwiftUI

struct CustomNameView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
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
                        .multilineTextAlignment(.center)
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .foregroundColor(.primaryText)
                        .accessibilityLabel("Qual é o seu nome?")
                        .accessibilityAddTraits(.isHeader)

                    Text("Feel free to use your nickname")
                        .font(.archivo(14, weight: .medium))
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .foregroundColor(.terciaryText)
                        .accessibilityLabel("Sinta-se à vontade para usar seu apelido")
                    
                }
                .multilineTextAlignment(.center)
                .padding(.top, 74)
                
                // Campo de texto
                VStack(alignment: .leading, spacing: 6) {
                    Text("Nickname")
                        .font(.archivo(16, weight: .medium))
                        .accessibilityHidden(true)
                        .foregroundColor(.secondaryText)
                        .accessibilityHidden(true)
                    
                    
                    TextField("Sam", text: $name)
                        .font(.archivo(16, weight: .medium))
                        .foregroundStyle(.terciaryText)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .foregroundStyle(.white)
                        )
                        .accessibilityLabel("Campo de Texto: Nome")
                        .accessibilityHint("Insira seu nome ou apelido para continuar.")
                }
                .padding(.horizontal, 32)
                
                Spacer()
                
                // Botão "Next"
                Button(action: {
                    isLoading = true
                    UIAccessibility.post(notification: .announcement, argument: "Salvando. Por favor, aguarde.")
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
                .accessibilityLabel(isLoading ? "Salvando" : "Próximo")
                .accessibilityHint(getButtonHint(name: name, isLoading: isLoading))
            }
            
            .background {
                Image(.backgroundStandard)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .accessibilityHidden(true)
                
            }
            .navigationBarBackButtonHidden(true)
            .navigationDestination(isPresented: $navigateToPhoto) {
                CustomProfilePicView()
            }
            .alert("Error", isPresented: $showErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Unable to save your name. Please try again.")
            }
            
            
        }
    }
    func getButtonHint(name: String, isLoading: Bool) -> String {
        if isLoading {
            return "Seu nome está sendo enviado. Aguarde..."
        } else if name.isEmpty {
            return "Desabilitado. Por favor, insira um nome para continuar."
        } else {
            return "Salva seu nome e avança para a próxima etapa."
        }
    }
}
