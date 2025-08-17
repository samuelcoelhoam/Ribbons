//
//  GameViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 13/08/25.
//

import SwiftUI
import AuthenticationServices

struct AuthView: View {
    let items: [FloatingItem] = [
        FloatingItem(imageName: "disco1",        xRatio: 0.08, yRatio: 0.12, delay: 0.0),
        FloatingItem(imageName: "book1",      xRatio: 0.32, yRatio: 0.58, delay: 0.3),
        FloatingItem(imageName: "game1",        xRatio: 0.9, yRatio: 0.34, delay: 0.6),
        FloatingItem(imageName: "disco2",  xRatio: 0.94, yRatio: 0.65, delay: 0.9),
        FloatingItem(imageName: "book2",        xRatio: 0.77, yRatio: 0.14, delay: 1.2),
        FloatingItem(imageName: "game2",        xRatio: 0.12, yRatio: 0.74, delay: 1.5),
        FloatingItem(imageName: "show1",      xRatio: 0.28, yRatio: 0.26, delay: 1.8),
        FloatingItem(imageName: "show2",       xRatio: 0.64, yRatio: 0.72, delay: 2.1)
    ]
    private var maxDelay: Double {
        (items.map { $0.delay }.max() ?? 0) + 0.5 // + duração da animação inicial
    }
    
    @State private var floatUp = false
    @State private var showText = false
    @State private var showSign = false
    @State private var paddingBottomText = 112
    
    @ObservedObject var authViewModel: AuthViewModel
    
    var body: some View {
        GeometryReader { geo in
            let baseWidth = geo.size.width
            let baseHeight = geo.size.height
            let safeInsets = geo.safeAreaInsets
            
            ZStack {
                Image(.backgroundStandard)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                ForEach(items, id: \.id) { item in
                    FloatingImage(item: item)
                }
                
                
                VStack {
                    Spacer()
                    if showText {
                        
                        
                        Text("Let’s start your new\njourney with your friends!")
                            .multilineTextAlignment(.center)
                            .font(.rowdies(24, weight: .bold))
                            .foregroundColor(.primaryText)
                            .padding(.bottom, CGFloat(paddingBottomText))
                    }
                    Spacer()
                    if showSign {
                        
                        
                        SignInWithAppleButton(.signIn) { request in
                            // Prepara a requisição
                            request.requestedScopes = [.email]
                        } onCompletion: { result in
                            // Trata o resultado da Apple e salva no modelo
                            switch result {
                            case .success(let auth):
                                if let credential = auth.credential as? ASAuthorizationAppleIDCredential {
                                    authViewModel.handleAppleCredential(credential)
                                }
                            case .failure(let error):
                                print("Erro no Sign in with Apple: \(error)")
                            }
                        }
                        .clipShape(.rect(cornerRadius: 48))
                        .signInWithAppleButtonStyle(.white)
                        .frame(width: baseWidth * 0.75, height: baseHeight * 0.062)
                        .padding(.horizontal)
                        .padding(.bottom, safeInsets.bottom + 24) // 👈 respeita barra home
                    }
                }
                
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()
            .onAppear {
                floatUp.toggle()
                DispatchQueue.main.asyncAfter(deadline: .now() + maxDelay) {
                    withAnimation(.easeIn(duration: 0.6)) {
                        showText = true
                        
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                        withAnimation(.easeIn(duration: 0.6)) {
                            paddingBottomText = 0
                            showSign = true
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    AuthView(authViewModel: AuthViewModel())
}
