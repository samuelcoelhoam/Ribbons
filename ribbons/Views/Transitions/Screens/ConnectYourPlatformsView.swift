//
//  ConnectYourPlatformsView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 25/08/25.
//

import SwiftUI

struct ConnectYourPlatformsView: View {
    let topRow = ["appleMusic", "spotify", "youtube"]
    let bottomRow = ["steam", "hardcover"]
    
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
                    
                    Spacer()
                }
            }
            .navigationBarBackButtonHidden(true)
        }
    }
}
