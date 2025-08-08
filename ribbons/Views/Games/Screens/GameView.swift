//
//  GameView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 08/08/25.
//

import SwiftUI

struct GameView: View {
    @ObservedObject var gameViewModel: GameViewModel
    @State private var profileURL = ""

    var body: some View {
        VStack(spacing: 16) {
            TextField("URL do seu perfil Steam", text: $profileURL)
                .textFieldStyle(.roundedBorder)
                .padding()

            Button("Buscar Top 3 jogos") {
                Task {
                    do {
                        try await gameViewModel.loadTop3SteamGames(from: profileURL)
                    } catch {
                        gameViewModel.errorMessage = error.localizedDescription
                    }
                }
            }
            .buttonStyle(.borderedProminent)

            if let error = gameViewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .padding()
            } else {
                List(gameViewModel.topGames) { game in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(game.name).font(.headline)
                            Text("Tempo total: \(game.playtime_forever) minutos")
                                .font(.subheadline)
                        }
                        Spacer()
                        if let img = game.img_logo_url {
                            AsyncImage(url: URL(string:
                             "http://media.steampowered.com/steamcommunity/public/images/apps/\(game.appid)/\(img).jpg")) { img in
                                img.resizable().frame(width: 50, height: 50)
                            } placeholder: {
                                ProgressView()
                            }
                        }
                    }
                }
            }
        }
        .padding()
    }
}
