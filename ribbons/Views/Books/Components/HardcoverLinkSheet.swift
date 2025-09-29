//
//  SteamLinkSheet.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 14/09/25.
//

import SwiftUI


struct HardcoverLinkSheet: View {
    @ObservedObject var bookViewModel: HardcoverAPIViewModel
    @State private var steamURL: String = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.offWhite.opacity(0.8)
                VStack(alignment: .leading, spacing: 25) {
                    Image("hardcover")
                        .resizable()
                        .frame(width: 42, height: 59)
                    Text("Connect your Hardcover account")
                        .font(.rowdies(26, weight: .regular))
                        .foregroundColor(.primaryText)
                        .multilineTextAlignment(.leading)
                    
                    VStack (alignment: .leading, spacing: 16) {
                        (Text("1. Go to your ") +
                        Text("Profile").fontWeight(.bold) +
                        Text(" on Hardcover."))
                            .foregroundColor(.secondaryText)
                        (Text("2. Open the ") +
                        Text("Settings").fontWeight(.bold) +
                        Text(" menu."))
                            .foregroundColor(.secondaryText)
                        (Text("3. Select the ") +
                        Text("Hardcover API").fontWeight(.bold) +
                        Text(" option."))
                            .foregroundColor(.secondaryText)
                        (Text("4. Copy your ") +
                        Text("Access Key.").fontWeight(.bold))
                            .foregroundColor(.secondaryText)
                        Text("5. Paste your steam profile URL below.")
                            .foregroundColor(.secondaryText)
                    }
                    
                    Button(action: {
                        if let copiedKey = UIPasteboard.general.string {
                            bookViewModel.apiKey = copiedKey
                            bookViewModel.saveApiKey()
                        } else {
                            bookViewModel.savedMessage = "No text found in clipboard"
                        }
                    }) {
                        Text("Paste Hardcover Access Key")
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
