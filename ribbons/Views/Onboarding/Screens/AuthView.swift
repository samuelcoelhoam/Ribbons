//
//  GameViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 13/08/25.
//

import SwiftUI
import AuthenticationServices
import os

struct AuthView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject var styleViewModel = AuthStyleViewModel()
    var log = Logger()
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack {
            GeometryReader { geo in
                let baseWidth = geo.size.width
                let baseHeight = geo.size.height
                
                ZStack {
                    Image(.backgroundStandard)
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea()
                        .accessibilityHidden(true)
                    
                    ForEach(FloatingItem.authItems, id: \.id) { item in
                        let size = styleViewModel.imageSize(for: geo, item: item)
                        
                        FloatingImage(styleViewModel: styleViewModel, item: item, geo: geo, size: size)
                            .accessibilityHidden(true)
                        
                    }
                    
                    
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()
                .onAppear {
                    styleViewModel.startAnimations(items: FloatingItem.authItems)
                }
            }
            
            VStack {
                Spacer()
                if styleViewModel.showText {
                    Text("Let’s start your new\njourney with your friends!")
                        .multilineTextAlignment(.center)
                        .font(.rowdies(24))
                        .foregroundColor(.primaryText)
                        .padding(.bottom, CGFloat(styleViewModel.paddingBottomText))
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityLabel("Let's start a new journey with friends!")
                        .lineLimit(nil)

                }
                Spacer()
                if styleViewModel.showSign {
                    SignInWithAppleButton(.signIn) { request in
                        request.requestedScopes = [.email]
                    } onCompletion: { result in
                        switch result {
                        case .success(let auth):
                            if let credential = auth.credential as? ASAuthorizationAppleIDCredential {
                                authViewModel.handleAppleCredential(credential)
                            }
                        case .failure(let error):
                            print("Erro no Sign in with Apple: \(error)")
                        }                    }
                    .clipShape(.rect(cornerRadius: 36))
                    .signInWithAppleButtonStyle( colorScheme == .dark ? .white : .black)
                    .frame(maxWidth: 300) // Mantém um limite de largura, mas não o fixa
                    .frame(height: 50) // Manter a altura mínima para o design, mas esteja ciente que pode cortar o texto em extremos.
                    // OU O MAIS SEGURO:
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 24)
                    .accessibilityHint("Inicia o processo de login seguro com sua conta Apple.")

                }
            }
            .padding(.horizontal)
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
    }
}
