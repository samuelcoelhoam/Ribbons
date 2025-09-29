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
    let topRow = ["appleMusic", "youtube"]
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
                ScrollView {
                    
                    VStack(spacing: 28) {
                        
                        // Título
                        Spacer().frame(height: 80)
                        
                        Text("Connect your \nplatforms")
                            .font(.rowdies(40, weight: .bold))
                            .foregroundColor(.primaryText)
                            .padding(30)
                            .font(.rowdies(40, weight: .bold))
                            .foregroundColor(.primaryText)
                            .multilineTextAlignment(.center)
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, 30)
                        
                        VStack(spacing: 25) {
                            HStack(spacing: 80) {
                                ForEach(topRow, id: \.self) { name in
                                    PlatformIconView(imageName: name)
                                }
                            }
                            .padding(.leading, -80)
                            
                            HStack(spacing: 80) {
                                ForEach(bottomRow, id: \.self) { name in
                                    PlatformIconView(imageName: name)
                                }
                            }
                            .padding(.leading, 80)
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 30)
                        
                        VStack(alignment: .center, spacing: 8) {
                            Text("Stay updated on what your friends are listening to, watching, reading, and playing!")
                                .font(.archivo(16, weight: .regular))
                                .lineLimit(nil)
                                .fixedSize(horizontal: false, vertical: true)
                                .foregroundColor(.gray)
                        }
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                        .padding(.top, 80)
                        
                        //                    Spacer()
                        
                        SliderButton(height: 30, maxWidth: 320, text: "Connect"){
                            showTermsOfUse = true
                        }
                        .padding(.bottom, 70)
                    }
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
