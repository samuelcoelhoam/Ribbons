//
//  BookPermissionView.swift
//  ribbons
//

import SwiftUI

struct BookPermissionView: View {
    @ObservedObject var bookViewModel: HardcoverAPIViewModel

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
                                if let copiedKey = UIPasteboard.general.string {
                                    bookViewModel.apiKey = copiedKey
                                    bookViewModel.saveApiKey()
                                } else {
                                    bookViewModel.savedMessage = "No text found in clipboard"
                                }
                            } label: {
                                ConnectButton(platform: "hardcover", size: 30)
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
//        NavigationStack {
//            VStack(spacing: 20) {
//                
//                HStack {
//                    Spacer()
//                    
//                    ProgressView(value: 3, total: 4)
//                        .frame(width: 100)
//                        .tint(.primaryText)
//                        .padding(.leading, 50)
//                    
//                    Spacer()
//                    
//                    Button {
//                        bookViewModel.updatePermissionStatus(.skipped)
//                    } label: {
//                        Text("Skip")
//                            .font(.archivo(14, weight: .bold))
//                            .foregroundStyle(.terciaryText)
//                    }
//                    .padding(.trailing, 25)
//                }
//                .frame(maxWidth: .infinity)
//
//                Text("Save your Hardcover API Key")
//                    .font(.headline)
//                
//                Button {
//                } label: {
//                    Text("Save from Clipboard")
//                        .foregroundColor(.white)
//                        .frame(maxWidth: .infinity)
//                        .padding()
//                        .background(Color.blue)
//                        .cornerRadius(10)
//                }
//                .padding(.horizontal, 30)
//                
//                if let message = bookViewModel.savedMessage {
//                    Text(message)
//                        .foregroundColor(.green)
//                        .font(.subheadline)
//                }
//                
//                Spacer()
//            }
//            .onAppear {
//                if let storedKey = UserDefaults.standard.string(forKey: "HardcoverAPIKey") {
//                    bookViewModel.apiKey = storedKey
//                }
//            }
//        }
    }
}

