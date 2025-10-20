//
//  SteamLinkSheet.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 04/09/25.
//

import SwiftUI


struct SteamLinkSheet: View {
    @ObservedObject var gameViewModel: GameViewModel
    @State private var steamURL: String = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.offWhite.opacity(0.8)
                ScrollView {
                    VStack(alignment: .leading, spacing: 25) {
                        Image("steam")
                            .resizable()
                            .frame(width: 59, height: 59)
                        Text("Connect your Steam account")
                            .font(.rowdies(26, weight: .regular))
                            .foregroundColor(.primaryText)
                            .multilineTextAlignment(.leading)
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        VStack (alignment: .leading, spacing: 22) {
                            (Text("1. Make sure your ") +
                             Text("profile and game ").fontWeight(.bold) +
                             Text("details are set to public"))
                            .foregroundColor(.secondaryText)
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                            
                            VStack (alignment: .leading, spacing: 8) {
                                Button(action: {
                                    openLink("https://help.steampowered.com/en/faqs/view/588C-C67D-0251-C276")
                                }) {
                                    HStack(spacing: 8) {
                                        Text("How to adjust your Steam Privacy Settings")
                                            .font(.archivo(14, weight: .regular))
                                            .foregroundStyle(.strongPinkButton)
                                        
                                        Image(.externalIcon)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 20, height: 20)
                                            .accessibilityHidden(true)
                                            .foregroundStyle(.strongPinkButton)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .center) // centraliza horizontalmente
                                    .padding(.vertical, 14)
                                    .background(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(Color.strongPinkButton, lineWidth: 1)
                                    )
                                }
                                (Text("You can change these settings in Steam’s ") +
                                 Text("Edit Profile → Privacy Settings").fontWeight(.bold))
                                .foregroundColor(.secondaryText)
                                .lineLimit(nil)
                                .fixedSize(horizontal: false, vertical: true)
                                .font(.archivo(12, weight: .regular))
                                .multilineTextAlignment(.leading)
                            }
                            Text("2. Paste your steam profile URL below.")
                                .foregroundColor(.secondaryText)
                                .lineLimit(nil)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        
                        Button(action: {
                            if let copiedKey = UIPasteboard.general.string {
                                Task {
                                    await gameViewModel.connectUser(with: copiedKey)
                                    dismiss() // Fecha o sheet depois de conectar
                                }
                            }
                        }) {
                            Text("Paste Steam profile URL")
                                .font(.archivo(16, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.ourWhite)
                                .cornerRadius(20)
                                .foregroundColor(.primaryText)
                        }
                    }
                    .padding(.top, 44)
                    .padding(.horizontal, 36)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
       

            .background(.ultraThinMaterial)
            .ignoresSafeArea()
        }
    }
    private func openLink(_ urlString: String) {
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }
}
