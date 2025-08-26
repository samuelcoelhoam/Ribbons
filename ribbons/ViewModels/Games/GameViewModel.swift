//
//  GameViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 08/08/25.
//

import SwiftUI

@MainActor
class GameViewModel: ObservableObject {
    @Published var topGames: [SteamGame] = []
    @Published var errorMessage: String? = nil
    @Published var isGameAuthorized: PermissionStatus
    
    private var userId: String?
    private let steamService = SteamService()
    private let userDefaultsKey = PermissionAccess.gamePermission
    
    init(userId: String?) {
        self.userId = userId
        isGameAuthorized = UserDefaults.standard.permissionStatus(forKey: userDefaultsKey)
    }
    
    func connectUser(with profileURL: String) async {
        errorMessage = nil
        do {
            try await steamService.validateProfileURL(profileURL)
            saveValidProfileURL(profileURL)
            updatePermissionStatus(.allowed)
            print("\(PermissionAccess.gamePermission)")
        } catch {
            errorMessage = steamService.errorMessage(from: error)
        }
    }
    
    func loadTop3SteamGames() async {
        errorMessage = nil
        topGames = []
        
        guard let savedURL = UserDefaults.standard.string(forKey: UserDefaultsKeys.steamProfileURL) else {
            errorMessage = "Nenhuma URL salva"
            return
        }
        
        do {
            let steamid = try await steamService.extractSteamID(from: savedURL)
            let games = try await steamService.fetchOwnedGames(for: steamid)
            let top3 = steamService.top3Games(from: games)
            topGames = top3
            
            Task {
                try? await Task.sleep(nanoseconds: 20 * 1_000_000_000)
                updatePermissionStatus(.allowed)
            }
        } catch {
            errorMessage = steamService.errorMessage(from: error)
        }
    }
    
    private func saveValidProfileURL(_ urlString: String) {
        UserDefaults.standard.set(urlString, forKey: UserDefaultsKeys.steamProfileURL)
    }
    
    private func updatePermissionStatus(_ status: PermissionStatus) {
        isGameAuthorized = status
        UserDefaults.standard.setPermissionStatus(status, forKey: userDefaultsKey)
    }
}
