//
//  BookPermissionView.swift
//  ribbons
//

import SwiftUI

struct BookPermissionView: View {
    @ObservedObject var bookViewModel: HardcoverAPIViewModel
    @State private var showHardcoverSheet = false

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
                            bookViewModel.updatePermissionStatus(.skipped)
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
                        Text("Connect Your \nReading")
                            .font(.rowdies(38, weight: .bold))
                            .foregroundColor(.primaryText)
                            .multilineTextAlignment(.leading)
                        
                        
                        Text("Connect your reading, show your style, and see what your friends are reading too.")
                            .font(.archivo(16, weight: .medium))
                            .foregroundColor(.terciaryText)
                            .padding(.trailing, 20)
                    }
                    .multilineTextAlignment(.leading)
                    .padding(.top, 20)
                    
                    HardCoverTrackView()
                        .padding(.top, 70)
                    
                    VStack {
                        HStack {
                            Button {
                                showHardcoverSheet = true
                            } label: {
                                ConnectButton(platform: "hardcover", size: 30)
                            }
                            .sheet(isPresented: $showHardcoverSheet) {
                                HardcoverLinkSheet(bookViewModel: bookViewModel)
                                    .presentationDetents([.height(UIScreen.main.bounds.height * 0.6)]) // permite médio e expandido
                                    .presentationDragIndicator(.visible)
                                    .presentationCornerRadius(25)
                                    .background(.clear) // garante transparência
                                       .presentationBackground(.clear) // iOS 17+
                            }
                        }
                        
                        
                        Button {
                            bookViewModel.updatePermissionStatus(.denied)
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
    }
}

