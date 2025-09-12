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
                VStack(spacing: 12) {
                    HStack {
                        Spacer()
                        
                        ProgressView(value: 4, total: 4)
                            .frame(width: 100)
                            .tint(.primaryText)
                        
                        Spacer()
                        
                    }
                    .frame(maxWidth: .infinity)
                    
                    // Título
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Connect Your\nGames")
                            .font(.rowdies(38, weight: .bold))
                            .foregroundColor(.primaryText)
                            .multilineTextAlignment(.leading)
                        
                        
                        Text("Sync with Steam and automatically share your games.")
                            .font(.archivo(16, weight: .medium))
                            .foregroundColor(.terciaryText)
                            .padding(.trailing, 20)
                    }
                    .multilineTextAlignment(.leading)
                    .padding(.top, 20)
                    
                    SteamTrackView()
                        .padding(.top, 70)
                    
                    VStack {
                        HStack {
                            Button {
                                showSteamSheet = true
                            } label: {
                                ConnectButton(platform: "steam", size: 30)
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
                            print("definir como denied")
                        } label: {
                            Text("I don't use either")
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
                
                    
//                if showSteamSheet {
//                    VStack {
//                        Spacer()
//                        ZStack {
//                            // Fundo blur (mostra o conteúdo por trás)
//                            
//                            
//                            VStack(spacing: 20) {
//                                Text("Paste your Steam profile URL")
//                                    .font(.headline)
//                                
//                                TextField("https://steamcommunity.com/id/...", text: .constant(""))
//                                    .textFieldStyle(.roundedBorder)
//                                    .padding(.horizontal)
//                                
//                                Button("Connect") {
//                                    showSteamSheet = false
//                                }
//                                .buttonStyle(.borderedProminent)
//                                
//                                Button("Cancel") {
//                                    showSteamSheet = false
//                                }
//                            }
//                            .padding()
//                        }
//                        
//                        .shadow(radius: 10)
//                        .frame(height: UIScreen.main.bounds.height * 0.62)
//                        .frame(maxWidth: .infinity)
//                        .padding(.horizontal, 20)
//                        .transition(.move(edge: .bottom))
//                        .background(Color.offWhite.opacity(0.65)
//                            .blur(radius: 0)
//                            .background(.ultraThinMaterial))
//                        .cornerRadius(25)
//                        .animation(.spring(), value: showSteamSheet)
//                        .zIndex(1) // garante que fique acima da tela de fundo
//                    }
//                    .ignoresSafeArea()
//                    .background(Color.black.opacity(0.3))
//                
//                }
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


//Button("Paste Steam profile URL") {
//    if let pastedURL = UIPasteboard.general.string {
//        Task {
//            await gameViewModel.connectUser(with: pastedURL)
//        }
//    } else {
//        gameViewModel.errorMessage = "Nenhum link encontrado na área de transferência."
//    }
//}
//.buttonStyle(.borderedProminent)
//.padding()
