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
    
    var body: some View {
        ZStack {
            GeometryReader { geo in
                let baseWidth = geo.size.width
                let baseHeight = geo.size.height
                let safeInsets = geo.safeAreaInsets
                
                ZStack {
                    Image(.backgroundStandard)
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea()
                    
                    ForEach(FloatingItem.authItems, id: \.id) { item in
                        let size = styleViewModel.imageSize(for: geo, item: item)
                        
                        FloatingImage(styleViewModel: styleViewModel, item: item, geo: geo, size: size)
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
                    .clipShape(.rect(cornerRadius: 48))
                    .signInWithAppleButtonStyle(.white)
                    .frame(width: 250, height: 50)
                    .padding(.bottom, 24)
                }
            }
            .padding(.horizontal)
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
    }
}
