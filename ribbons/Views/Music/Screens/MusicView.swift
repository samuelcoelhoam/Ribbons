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
            VStack(spacing: 12) {
                // Header com progresso e Skip
                HStack {
                    Spacer()
                    
                    ProgressView(value: 1, total: 5)
                        .frame(width: 100)
                        .tint(.primaryText)
                        .padding(.leading, 50)
                    
                    Spacer()
                    
                    Button {
                        musicViewModel.updatePermissionStatus(.denied)
                    } label: {
                        Text("Skip")
                            .font(.archivo(14, weight: .bold))
                            .foregroundStyle(.terciaryText)
                    }
                    .padding(.trailing, 25)
                }
                .frame(maxWidth: .infinity)
                
                // Título
                VStack(alignment: .leading, spacing: 12) {
                    Text("Connect Your Music")
                        .font(.rowdies(34, weight: .bold))
                        .foregroundColor(.primaryText)
                        .padding(.horizontal, 70)
                    
                    Text("Connect your music service with just one tap, automatic updates to your shelf, no hassle.")
                        .font(.archivo(16, weight: .medium))
                        .foregroundColor(.terciaryText)
                        .padding(.horizontal, 70)
                }
                .multilineTextAlignment(.leading)
                .padding(.top, 20)
                .padding()
                
                TrackView()
                    .padding(.top, 70)
                
                VStack {
                    // Botões Spotify e Apple Music
                    HStack {
                        Button {
                            musicViewModel.loginWithSpotify()
                        } label: {
                            ConnectButton(platform: "spotify", size: 20)
                        }
                        
                        Button {
                            Task {
                                await musicViewModel.requestAppleMusicAuthorization()
                            }
                        } label: {
                            ConnectButton(platform: "appleMusic", size: 30)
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
            .background {
                Image(.backgrounSecondary)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }
        }
    }
}


#Preview {
    MusicView(musicViewModel: MusicViewModel())
}
