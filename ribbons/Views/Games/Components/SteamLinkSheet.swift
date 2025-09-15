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
                VStack(alignment: .leading, spacing: 25) {
                    Image("steam")
                        .resizable()
                        .frame(width: 59, height: 59)
                    Text("Connect your Steam account")
                        .font(.rowdies(26, weight: .regular))
                        .foregroundColor(.primaryText)
                        .multilineTextAlignment(.leading)
                    
                    VStack (alignment: .leading, spacing: 16) {
                        (Text("1. Make sure your ") +
                        Text("profile ").fontWeight(.bold) +
                         Text("and ").fontWeight(.bold) +
                         Text("game ").fontWeight(.bold) +
                        Text("details are set to public"))
                            .foregroundColor(.secondaryText)
                        
                        Text("2. Paste your steam profile URL below.")
                            .foregroundColor(.secondaryText)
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
                            .font(.archivo(16, weight: .regular))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(20)
                            .foregroundColor(.primaryText)
                    }
                }
                .padding(.horizontal, 36)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
       

            .background(.ultraThinMaterial)
            .ignoresSafeArea()
        }
    }
}
