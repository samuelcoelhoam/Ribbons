//
//  SpotifyAuthViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 07/08/25.
//

import Foundation

@MainActor
class SpotifyAuthViewModel: ObservableObject {
    private let spotify = SpotifyManager()
    @Published var tracks: [String] = []
    @Published var artists: [ArtistInfo] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    func loginWithSpotify() {
        let verifier = spotify.generateCodeVerifier(length: 64)
        let challenge = spotify.generateCodeChallenge(verifier)
        spotify.startSpotifyAuthentication(codeVerifier: verifier, codeChallenge: challenge)
    }
    
    func handleCallbackURL(_ url: URL) {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let code = components.queryItems?.first(where: { $0.name == "code" })?.value else {
            print("No code found in callback URL")
            return
        }
        
        spotify.getWebToken(code: code)
    }
    
    func loadRecentlyPlayed() {
        isLoading = true
        errorMessage = nil

        Task {
            do {
                let trackNames = try await spotify.fetchLatestTracks()
                self.tracks = trackNames
            } catch {
                self.errorMessage = "Erro ao buscar músicas: \(error.localizedDescription)"
            }

            isLoading = false
        }
    }
    
    func loadTopArtists() {
        isLoading = true
        errorMessage = nil

        Task {
            do {
                let topArtists = try await spotify.fetchTopArtists()
                self.artists = topArtists
            } catch {
                self.errorMessage = "Erro ao buscar artistas: \(error.localizedDescription)"
            }

            isLoading = false
        }
    }

}
