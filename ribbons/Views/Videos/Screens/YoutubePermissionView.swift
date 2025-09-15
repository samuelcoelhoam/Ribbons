//
//  YoutubePermissionView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 14/08/25.
//

import SwiftUI
import GoogleSignIn
import UIKit

struct YoutubePermissionView: View {
    @ObservedObject var videoViewModel: YoutubeViewModel
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack(spacing: 12) {
                    HStack {
                        Spacer()
                        
                        ProgressView(value: 2, total: 4)
                            .frame(width: 100)
                            .tint(.primaryText)
                        
                        Spacer()
                        
                        Button {
                            videoViewModel.updatePermissionStatus(.skipped)
                        } label: {
                            Text("Skip")
                                .font(.archivo(16, weight: .medium))
                                .foregroundStyle(.terciaryText)
                        }
                        .padding(.leading, -25)
                    }
                    .frame(maxWidth: .infinity)
                    
                    // Título
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Connect What \nYou Watch")
                            .font(.rowdies(38, weight: .bold))
                            .foregroundColor(.primaryText)
                            .multilineTextAlignment(.leading)
                        
                        
                        Text("Connect your service and let your friends stay in the loop about what you're watching.")
                            .font(.archivo(16, weight: .medium))
                            .foregroundColor(.terciaryText)
                            .padding(.trailing, 20)
                    }
                    .multilineTextAlignment(.leading)
                    .padding(.top, 20)
                    
                    YoutubeTrackView()
                        .padding(.top, 70)
                    
                    VStack {
                        HStack {
                            Button {
                                videoViewModel.signIn()
                            } label: {
                                ConnectButton(platform: "youtube", size: 30)
                            }
                        }
                        
                        
                        Button {
                            videoViewModel.updatePermissionStatus(.denied)
                        } label: {
                            Text("I don't use")
                                .font(.archivo(16, weight: .semiBold))
                                .foregroundStyle(.secondaryText)
                        }
                        .padding()
                        
                        HStack {
                            Button {
                                print("ir pro termos de uso")
                            } label: {
                                Text("Terms of use")
                                    .font(.archivo(16, weight: .bold))
                                    .foregroundStyle(.accent)
                            }
                            
                            Text("e")
                                .font(.archivo(16, weight: .bold))
                                .foregroundStyle(.terciaryText)
                            
                            Button {
                                print("ir pro termos de privacidade")
                            } label: {
                                Text("Privacy Policy")
                                    .font(.archivo(16, weight: .bold))
                                    .foregroundStyle(.accent)
                            }
                        }
                    }
                }
                .padding(.horizontal, 36)
            }
            .background {
                Image(.backgrounSecondary)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }
            
        }
        .onAppear {
            videoViewModel.attemptAutoLogin()
        }
    }
}
