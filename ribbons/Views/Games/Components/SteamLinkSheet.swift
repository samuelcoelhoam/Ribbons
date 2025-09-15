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
                VStack(spacing: 25) {
                    Image("steam")
                        .resizable()
                        .frame(width: 42, height: 59)
                    Text("Connect your Hardcover account")
                        .font(.rowdies(26, weight: .regular))
                        .foregroundColor(.primaryText)
                        .multilineTextAlignment(.leading)
                    
                    VStack (spacing: 16) {
                        Text("1. Go to your ") +
                        Text("Profile").fontWeight(.bold) +
                        Text(" on Hardcover.")
                        Text("2. Open the ") +
                        Text("Settings").fontWeight(.bold) +
                        Text(" menu.")
                        Text("3. Select the ") +
                        Text("Hardcover API").fontWeight(.bold) +
                        Text(" option.")
                        Text("4. Copy your ") +
                        Text("Access Key.").fontWeight(.bold)
                        Text("5. Paste your steam profile URL below.")
                    }
                    Text("Paste your Steam profile URL")
                        .font(.headline)
                        .foregroundColor(.black) // Garante contraste
                    
                    TextField("https://steamcommunity.com/id/...", text: $steamURL)
                        .textFieldStyle(.roundedBorder)
                        .padding(.horizontal)
                    
                    Button("Connect") {
                        Task {
                            await gameViewModel.connectUser(with: steamURL)
                            dismiss() // Fecha o sheet depois de conectar
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
       

            .background(.ultraThinMaterial)
            .ignoresSafeArea()
        }
    }
}
