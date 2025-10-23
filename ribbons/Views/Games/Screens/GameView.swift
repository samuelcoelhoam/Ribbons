//
//  GameView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 08/08/25.
//

import SwiftUI

import SwiftUI

struct GameView: View {
    @ObservedObject var gameViewModel: GameViewModel
    @State private var showSteamSheet = false
    @State private var offsetX: CGFloat = 0
    
    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack(spacing: 12) {
                        HStack {
                            Spacer()
                            
                            ProgressView(value: 4, total: 4)
                                .frame(width: 100)
                                .tint(.primaryText)
                            
                            Spacer()
                            
                            Button {
                                gameViewModel.updatePermissionStatus(.skipped)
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
                            Text("Connect your\ngames")
                                .font(.rowdies(38, weight: .bold))
                                .foregroundColor(.primaryText)
                                .multilineTextAlignment(.leading)
                                .lineLimit(nil)
                                .fixedSize(horizontal: false, vertical: true)
                            
                            Text("Sync with Steam and automatically share the games you’re playing.")
                                .font(.archivo(16, weight: .medium))
                                .foregroundColor(.terciaryText)
                                .padding(.trailing, 20)
                                .lineLimit(nil)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .multilineTextAlignment(.leading)
                        .padding(.top, 20)
                        
                        SteamTrackView()
                            .padding(.top, 70)
                        
                        VStack {
                            HStack {
                                Button {
                                    showSteamSheet = true
                                } label: {
                                    ConnectButton(platform: "steam", size: 32)
                                }
                                .sheet(isPresented: $showSteamSheet) {
                                    SteamLinkSheet(gameViewModel: gameViewModel)
                                        .presentationDetents([.height(UIScreen.main.bounds.height * 0.6)]) // permite médio e expandido
                                        .presentationDragIndicator(.visible)
                                        .presentationCornerRadius(25)
                                        .background(.clear) // garante transparência
                                        .presentationBackground(.clear) // iOS 17+
                                }
                            }
                            
                            
                            Button {
                                gameViewModel.updatePermissionStatus(.denied)
                            } label: {
                                Text("I don't use")
                                    .font(.archivo(16, weight: .semiBold))
                                    .foregroundStyle(.secondaryText)
                            }
                            .padding()
                        }
                    }
                    .padding(.top, 40)
                    .padding(.horizontal, 36)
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

