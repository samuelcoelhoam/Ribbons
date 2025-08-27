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

    var body: some View {
        VStack(spacing: 16) {
            
            HStack {
                Spacer()
                
                ProgressView(value: 2, total: 4)
                    .frame(width: 100)
                    .tint(.primaryText)
                    .padding(.leading, 50)
                
                Spacer()
                
                Button {
                    gameViewModel.updatePermissionStatus(.skipped)
                } label: {
                    Text("Skip")
                        .font(.archivo(14, weight: .bold))
                        .foregroundStyle(.terciaryText)
                }
                .padding(.trailing, 25)
            }
            .frame(maxWidth: .infinity)
            
            
            Button("Paste Steam profile URL") {
                if let pastedURL = UIPasteboard.general.string {
                    Task {
                        await gameViewModel.connectUser(with: pastedURL)
                    }
                } else {
                    gameViewModel.errorMessage = "Nenhum link encontrado na área de transferência."
                }
            }
            .buttonStyle(.borderedProminent)
            .padding()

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
                        if let img = game.img_icon_url {
                            AsyncImage(url: URL(string:
                             "https://media.steampowered.com/steamcommunity/public/images/apps/\(game.appid)/\(img).jpg")) { image in
                                image
                                    .resizable()
                                    .frame(width: 50, height: 50)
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
