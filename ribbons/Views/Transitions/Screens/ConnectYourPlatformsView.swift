//
//  ConnectYourPlatformsView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 25/08/25.
//

import SwiftUI

enum ActiveSheet {
    case terms
    case privacy
}

struct ConnectYourPlatformsView: View {
    let topRow = ["appleMusic", "spotify", "youtube"]
    let bottomRow = ["steam", "hardcover"]
    @Binding var showIntro : Bool
    @State var showTermsOfUse = false
    @State var showPrivacyPolicy = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Image(.backgroundStandard)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                VStack(spacing: 28) {
                    
                    // Título
                    VStack(spacing: 8) {
                        Text("Connect your platforms")
                            .font(.rowdies(40, weight: .bold))
                            .foregroundColor(.primaryText)
                            .padding(30)
                    }
                    .multilineTextAlignment(.center)
                    .padding(.top, 120)
                    
                    VStack(spacing: 25) {
                        HStack(spacing: 40) {
                            ForEach(topRow, id: \.self) { name in
                                PlatformIconView(imageName: name)
                            }
                        }
                        
                        HStack(spacing: 40) {
                            ForEach(bottomRow, id: \.self) { name in
                                PlatformIconView(imageName: name)
                            }
                        }
                    }
                    .padding()
                    .padding(.horizontal, 24)
                    
                    VStack(spacing: 8) {
                        Text("Stay updated on what your friends are listening to, watching, reading, and playing!")
                            .font(.archivo(16, weight: .regular))
                            .foregroundColor(.gray)
                    }
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.top, 80)
                    
//                    Spacer()
                    
                    SliderButton(text: "Connect") {
                        showTermsOfUse = true
                    }
                    .padding(.bottom, 60)
                }
            }
            .navigationBarBackButtonHidden(true)
            
            .sheet(isPresented: $showTermsOfUse) {
                TermsOfUseView(showPrivacyPolicy: $showPrivacyPolicy)
                    .presentationBackground(.thinMaterial)
                    .presentationDetents([.large, .medium])
                    .presentationDragIndicator(.visible)
                    .padding(.top, 60)
            }
            
            .sheet(isPresented: $showPrivacyPolicy) {
                PrivacyPolicyView(showIntro: $showIntro)
                    .presentationBackground(.thinMaterial)
                    .presentationDetents([.large, .medium])
                    .presentationDragIndicator(.visible)
                    .padding(.top, 60)
            }
        }
    }
}
