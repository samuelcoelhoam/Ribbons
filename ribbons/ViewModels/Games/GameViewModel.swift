//
//  GameViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 08/08/25.
//

import SwiftUI
import CloudKit

@MainActor
class GameViewModel: ObservableObject {
    @Published var topGames: [SteamGame] = []
    @Published var errorMessage: String? = nil
    @Published var isGameAuthorized: PermissionStatus
    
    private var userId: String
    private let steamService = SteamService()
    private let userDefaultsKey = PermissionAccess.gamePermission
    
    init(userRepo: UserRepository = .shared) {
        self.userId = userRepo.currentUser?.recordID.recordName ?? ""
        isGameAuthorized = UserDefaults.standard.permissionStatus(forKey: userDefaultsKey)
    }
    
    func updateUserId(_ id: String) {
        self.userId = id
    }
    
    func connectUser(with profileURL: String) async {
        errorMessage = nil
        do {
            let steamid = try await steamService.extractSteamID(from: profileURL)
            let normalizedURL = "https://steamcommunity.com/profiles/\(steamid)"
            saveValidProfileURL(normalizedURL)
            updatePermissionStatus(.allowed)
            print("\(PermissionAccess.gamePermission)")
        } catch {
            errorMessage = steamService.errorMessage(from: error)
        }
    }
    
    func loadTop3SteamGames() async {
        errorMessage = nil
        topGames = []
        
        guard let data = KeychainHelper.shared.read(service: "steam", account: "userURL"),
                let savedURL = String(data: data, encoding: .utf8) else {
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
        
        if let data = urlString.data(using: .utf8) {
            KeychainHelper.shared.save(data, service: "steam", account: "userURL")
        }
        
        let recordID = CKRecord.ID(recordName: userId)
        
        CloudKitService.shared.update(in: CloudKitService.shared.privateDB, recordID: recordID, modify: { record in
            record["steamURL"] = urlString as CKRecordValue
            
        }) { result in
            switch result {
            case .success:
                print("URL da Steam salvo com sucesso!")
            case .failure(let error):
                print("Erro ao salvar URL da Steam: \(error)")
            }
        }
        
    }
    
    func updatePermissionStatus(_ status: PermissionStatus) {
        isGameAuthorized = status
        UserDefaults.standard.setPermissionStatus(status, forKey: userDefaultsKey)
    }
}
