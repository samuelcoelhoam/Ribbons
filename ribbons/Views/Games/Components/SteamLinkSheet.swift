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
                VStack(spacing: 20) {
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
