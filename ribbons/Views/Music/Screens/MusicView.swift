//
//  ContentView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 01/08/25.
//

import SwiftUI

struct MusicView: View {
    @ObservedObject var musicViewModel: MusicViewModel
    
    @State private var offsetX: CGFloat = 0
    
    var body: some View {
        NavigationStack {
            ZStack {
                
                
                VStack(spacing: 12) {
                    // Header com progresso e Skip
                    HStack {
                        Button {
                            print()
                        } label: {
                            ConnectButton(platform: "spotify", size: 20)
                        }
                        Spacer()
                        
                        ProgressView(value: 1, total: 4)
                            .frame(width: 100)
                            .tint(.primaryText)
                        
                        Spacer()
                        
                        Button {
                            musicViewModel.updatePermissionStatus(.skipped)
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
                        Text("Connect Your\nMusic")
                            .font(.rowdies(34, weight: .bold))
                            .foregroundColor(.primaryText)
                        
                        Text("Connect your music service with just one tap, automatic updates to your shelf, no hassle.")
                            .font(.archivo(16, weight: .medium))
                            .foregroundColor(.terciaryText)
                    }
                    .multilineTextAlignment(.leading)
                    .padding(.top, 20)
                    
                    TrackView()
                        .padding(.top, 70)
                    
                    VStack {
                        // Botões Spotify e Apple Music
                        HStack (spacing: 20) {
                            Button {
//                                musicViewModel.loginWithSpotify()
                            } label: {
                                ConnectButton(platform: "spotify", size: 26)
                            }
                            
                            Button {
                                Task {
                                    await musicViewModel.requestAppleMusicAuthorization()
                                }
                            } label: {
                                ConnectButton(platform: "appleMusic", size: 32)
                            }
                        }
                        
                        Button {
                            musicViewModel.updatePermissionStatus(.denied)
                        } label: {
                            Text("I don't use either")
                                .font(.archivo(16, weight: .bold))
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
    }
}

