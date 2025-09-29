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
                ScrollView {
                    
                    VStack(spacing: 12) {
                        // Header com progresso e Skip
                        HStack {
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
                            Text("Connect your\nmusic")
                                .font(.rowdies(38, weight: .bold))
                                .foregroundColor(.primaryText)
                                .multilineTextAlignment(.leading)
                                .lineLimit(nil)
                                .fixedSize(horizontal: false, vertical: true)
                            
                            Text("Connect your music service with just one tap, automatic updates to your shelf, no hassle.")
                                .font(.archivo(16, weight: .medium))
                                .foregroundColor(.terciaryText)
                                .padding(.trailing, 20)
                                .lineLimit(nil)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .multilineTextAlignment(.leading)
                        .padding(.top, 20)
                        
                        TrackView()
                            .padding(.top, 75)
                            .padding(.bottom, 20)
                        
                        VStack {
                            HStack {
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
                                Text("I don't use")
                                    .font(.archivo(16, weight: .semiBold))
                                    .foregroundStyle(.secondaryText)
                            }
                            .padding()
                        }
                    }
                    .padding(.horizontal, 36)
                }
            }
            .background {
                Image(.backgrounSecondary)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }
            .alert("Apple Music não disponível", isPresented: $musicViewModel.showNoAppleMusicAccountAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Você precisa ter uma conta Apple Music ativa para pesquisar artistas e conectar sua música.")
            }
        }
    }
}
