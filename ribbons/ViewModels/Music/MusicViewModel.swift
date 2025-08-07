//
//  MusicViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 05/08/25.
//

import MusicKit
import UIKit

@MainActor
class MusicViewModel: ObservableObject {
    private let spotify = SpotifyManager()
    @Published var isMusicAuthorized: Bool = false
    @Published var statusMessage: String = "Aguardando autorização"
    @Published var tracks: [String] = []
    @Published var artists: [ArtistInfo] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var authorizationStatus: MusicAuthorization.Status = .notDetermined
    
    init() {
        checkAuthorizationStatus()
    }
    
    func checkAuthorizationStatus() {
        authorizationStatus =  MusicAuthorization.currentStatus
        isMusicAuthorized = (authorizationStatus == .authorized)
        statusMessage = isMusicAuthorized ? "Acesso autorizado" : "Aguardando autorização"
    }
    
    func requestMusicAuthorization() async {
        authorizationStatus = MusicAuthorization.currentStatus
        
        switch authorizationStatus {
        case .notDetermined:
            let newStatus = await MusicAuthorization.request()
            authorizationStatus = newStatus
            updateStatus(newStatus)
            
        case .denied:
            openAppSettings()
            
        case .restricted:
            statusMessage = "O acesso à mídia está restrito."
            
        case .authorized:
             updateStatus(.authorized)
            
        @unknown default:
            break
        }
        
        if authorizationStatus == .authorized {
                await MainActor.run {
                    isMusicAuthorized = true
                }
            }
    }
    
    private func updateStatus(_ status: MusicAuthorization.Status) {
        isMusicAuthorized = (status == .authorized)
        statusMessage = isMusicAuthorized ? "Acesso autorizado" : "Aguardando autorização"
    }
    
    private func openAppSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString),
              UIApplication.shared.canOpenURL(url) else { return }
        UIApplication.shared.open(url)
    }
    
    func loginWithSpotify() {
        let verifier = spotify.generateCodeVerifier(length: 64)
        let challenge = spotify.generateCodeChallenge(verifier)
        spotify.startSpotifyAuthentication(codeVerifier: verifier, codeChallenge: challenge)
        isMusicAuthorized = true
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
