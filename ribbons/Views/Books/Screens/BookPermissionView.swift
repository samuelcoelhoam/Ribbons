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
                ScrollView {
                    VStack(spacing: 12) {
                        HStack {
                            Spacer()
                            
                            ProgressView(value: 3, total: 4)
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
                            Text("Connect your \nreading")
                                .font(.rowdies(38, weight: .bold))
                                .foregroundColor(.primaryText)
                                .multilineTextAlignment(.leading)
                                .lineLimit(nil)
                                .fixedSize(horizontal: false, vertical: true)
                            
                            Text("Connect the books you’ve read or want to read and see what your friends are discovering too.")
                                .font(.archivo(16, weight: .medium))
                                .foregroundColor(.terciaryText)
                                .padding(.trailing, 20)
                                .lineLimit(nil)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .multilineTextAlignment(.leading)
                        .padding(.top, 20)
                        
                        HardCoverTrackView()
                            .padding(.top, 70)
                        
                        VStack {
                            HStack {
                                Button {
                                    showHardcoverSheet = true
                                } label: {
                                    ConnectButton(platform: "hardcover", size: 32)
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

