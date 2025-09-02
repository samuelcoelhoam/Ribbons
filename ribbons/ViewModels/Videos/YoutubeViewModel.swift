//
//  YoutubeViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 13/08/25.
//

import Foundation
import GoogleSignIn
import CloudKit
import os

@MainActor
class YoutubeViewModel: ObservableObject {
    @Published var isSignedIn = false
    @Published var accessToken: String?
    @Published var isVideoAuthorized: PermissionStatus
    private let userDefaultsKey = PermissionAccess.videoPermission
    private var userId: String
    
    var log = Logger()
    
    init(userId: String) {
        self.userId = userId
        isVideoAuthorized = UserDefaults.standard.permissionStatus(forKey: userDefaultsKey)
        
        attemptAutoLogin()
    }
    
    func updateUserId(_ id: String) {
        self.userId = id
    }
    
    func attemptAutoLogin() {
        if let user = GIDSignIn.sharedInstance.currentUser {
            refreshToken(for: user)
            isSignedIn = true
        } else {
            GIDSignIn.sharedInstance.restorePreviousSignIn { [weak self] user, error in
                guard let self = self else { return }
                if let user = user {
                    self.refreshToken(for: user)
                    self.isSignedIn = true
                    updatePermissionStatus(.allowed)
                } else {
                    print("Nenhum usuário restaurado:", error?.localizedDescription ?? "desconhecido")
                    self.isSignedIn = false
                }
            }
        }
    }

    func signIn() {
        guard let rootViewController = UIApplication.shared.connectedScenes
            .compactMap({ ($0 as? UIWindowScene)?.keyWindow?.rootViewController })
            .first else {
            return
        }

        GIDSignIn.sharedInstance.signIn(
                    withPresenting: rootViewController,
                    hint: nil,
                    additionalScopes: ["https://www.googleapis.com/auth/youtube.readonly"]
                ) { [weak self] result, error in
            guard let self = self else { return }
            
            if let error = error {
                print("Erro ao fazer login:", error.localizedDescription)
                return
            }
            
            guard let user = result?.user else {
                print("Usuário não retornado")
                return
            }
            
            self.refreshToken(for: user)
            self.isSignedIn = true
            updatePermissionStatus(.allowed)
        }
    }
    private func saveYoutubeAccessToken(_ youtubeToken: String) {
        
        if let data = youtubeToken.data(using: .utf8) {
            KeychainHelper.shared.save(data, service: "youtube", account: "userToken")
            if let userIdData = KeychainHelper.shared.read(service: "youtube", account: "userToken"),
               let userId = String(data: userIdData, encoding: .utf8) {
                print(userId)
            }
        }
        
        guard !userId.isEmpty else {
            log.error("error: userID vazio")
            return
        }
        
        let recordID = CKRecord.ID(recordName: userId)
        
        CloudKitService.shared.update(recordID: recordID, modify: { record in
            record["youtubeToken"] = youtubeToken as CKRecordValue
            
        }) { result in
            switch result {
            case .success:
                print("Token do Youtube salvo com sucesso!")
            case .failure(let error):
                print("Erro ao salvar Token do Youtube: \(error)")
            }
        }
        
    }
    
    private func refreshToken(for user: GIDGoogleUser) {
        user.refreshTokensIfNeeded { [weak self] user, error in
            guard let self = self else { return }
            
            if let error = error {
                print("Erro ao atualizar token:", error.localizedDescription)
                self.isSignedIn = false
                return
            }
            
            if let token = user?.accessToken.tokenString {
                print("Token atualizado:", token)
                self.accessToken = token
                saveYoutubeAccessToken(token)
                UserDefaults.standard.set(token, forKey: "youtubeAccessToken")
            }
        }
    }
    
    func signOut() {
        GIDSignIn.sharedInstance.signOut()
        self.isSignedIn = false
        self.accessToken = nil
        UserDefaults.standard.removeObject(forKey: "youtubeAccessToken")
        KeychainHelper.shared.delete(service: "youtube", account: "youtubeAccessToken")

    }


    
    func fetchYouTubeChannelInfo() {
        guard let token = UserDefaults.standard.string(forKey: "youtubeAccessToken") else {
            print("Nenhum access token disponível")
            return
        }
        
        let url = URL(string: "https://www.googleapis.com/youtube/v3/channels?part=snippet,statistics&mine=true")!
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            
            if let error = error {
                print("Erro na requisição:", error.localizedDescription)
                return
            }
            
            if data == nil {
                print("Nenhum dado recebido")
                return
            }
            
        }.resume()
    }
    
    func fetchAllSubscriptions(pageToken: String? = nil, completion: @escaping ([Channel]) -> Void) {
        guard let token = UserDefaults.standard.string(forKey: "youtubeAccessToken") else {
            print("Nenhum token de acesso disponível")
            completion([])
            return
        }

        var urlString = "https://www.googleapis.com/youtube/v3/subscriptions?part=snippet&mine=true&maxResults=10"
        if let pageToken = pageToken {
            urlString += "&pageToken=\(pageToken)"
        }
        
        guard let url = URL(string: urlString) else {
            completion([])
            return
        }
        
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                print("Erro:", error.localizedDescription)
                completion([])
                return
            }
            
            guard let data = data else {
                completion([])
                return
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let items = json["items"] as? [[String: Any]] {
                    
                    let channels: [Channel] = items.compactMap { item in
                        guard let snippet = item["snippet"] as? [String: Any] else { return nil }
                        let name = snippet["title"] as? String
                        let thumbnails = (snippet["thumbnails"] as? [String: Any])?["default"] as? [String: Any]
                        let icon = thumbnails?["url"] as? String
                        return Channel(name: name, icon: icon)
                    }
                    
                    DispatchQueue.main.async {
                        completion(channels)
                    }
                    
                } else {
                    completion([])
                }
            } catch {
                print("Erro ao parsear JSON:", error)
                completion([])
            }
        }.resume()
    }

    

    func fetchLikedVideos(pageToken: String? = nil, completion: @escaping ([Video]) -> Void) {
            guard let token = UserDefaults.standard.string(forKey: "youtubeAccessToken") else {
                print("Nenhum token de acesso disponível")
                completion([])
                return
            }
            
            var urlString = "https://www.googleapis.com/youtube/v3/playlistItems?part=snippet,contentDetails&playlistId=LL&maxResults=10"
            if let pageToken = pageToken {
                urlString += "&pageToken=\(pageToken)"
            }
            
            guard let url = URL(string: urlString) else {
                completion([])
                return
            }
            
            var request = URLRequest(url: url)
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            
            URLSession.shared.dataTask(with: request) { data, _, error in
                if let error = error {
                    print("Erro:", error.localizedDescription)
                    completion([])
                    return
                }
                
                guard let data = data else {
                    completion([])
                    return
                }
                
                do {
                    if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let items = json["items"] as? [[String: Any]] {
                        
                        let videos: [Video] = items.compactMap { item in
                            guard let snippet = item["snippet"] as? [String: Any] else { return nil }
                            
                            let title = snippet["title"] as? String
                            let description = snippet["description"] as? String
                            let channelTitle = snippet["channelTitle"] as? String
                            
                            let thumbnails = snippet["thumbnails"] as? [String: Any]
                            let defaultThumb = (thumbnails?["medium"] ?? thumbnails?["default"]) as? [String: Any]
                            let thumbnailURL = defaultThumb?["url"] as? String
                            
                            let channel = Channel(name: channelTitle, icon: nil)
                            
                            return Video(title: title,
                                         channel: channel,
                                         thumbnail: thumbnailURL,
                                         description: description)
                        }
                        
                        DispatchQueue.main.async {
                            completion(videos)
                        }
                    } else {
                        DispatchQueue.main.async {
                            completion([])
                        }
                    }
                } catch {
                    print("Erro ao parsear JSON:", error)
                    DispatchQueue.main.async {
                        completion([])
                    }
                }
            }.resume()
        }
//        let recordID = CKRecord.ID(recordName: userId)
//        
//        CloudKitService.shared.update(recordID: recordID, modify: { record in
//            record["youtubeToken"] = youtubeToken as CKRecordValue
//            
//        }) { result in
//            switch result {
//            case .success:
//                print("Token do Youtube salvo com sucesso!")
//            case .failure(let error):
//                print("Erro ao salvar Token do Youtube: \(error)")
//            }
//        }
        
    
    

    func logout() {
        UserDefaults.standard.removeObject(forKey: "youtubeAccessToken")
        UserDefaults.standard.removeObject(forKey: "youtubeRefreshToken")
        KeychainHelper.shared.delete(service: "youtube", account: "youtubeAccessToken")
        KeychainHelper.shared.delete(service: "youtube", account: "youtubeRefreshToken")
        
        GIDSignIn.sharedInstance.signOut()
        
        print("Usuário desconectado do YouTube e tokens removidos")
    }
    
    func updatePermissionStatus(_ status: PermissionStatus) {
        isVideoAuthorized = status
        UserDefaults.standard.setPermissionStatus(status, forKey: userDefaultsKey)
    }
}


////
////  YoutubeViewModel.swift
////  ribbons
////
////  Created by Jessica Rodrigues on 13/08/25.
////
//
//import Foundation
//import GoogleSignIn
//import CloudKit
//
//@MainActor
//class YoutubeViewModel: ObservableObject {
//    @Published var isSignedIn = false
//    @Published var accessToken: String?
//    @Published var isVideoAuthorized: PermissionStatus
//    
//    private var userId: String
//    private let userDefaultsKey = PermissionAccess.videoPermission
//    
//    init(userId: String) {
//        self.userId = userId
//        isVideoAuthorized = UserDefaults.standard.permissionStatus(forKey: userDefaultsKey)
//        
//        attemptAutoLogin()
//    }
//    
//    func attemptAutoLogin() {
//        if let user = GIDSignIn.sharedInstance.currentUser {
//            refreshToken(for: user)
//            isSignedIn = true
//        } else {
//            GIDSignIn.sharedInstance.restorePreviousSignIn { [weak self] user, error in
//                guard let self = self else { return }
//                if let user = user {
//                    self.refreshToken(for: user)
//                    self.isSignedIn = true
//                    updatePermissionStatus(.allowed)
//                } else {
//                    print("Nenhum usuário restaurado:", error?.localizedDescription ?? "desconhecido")
//                    self.isSignedIn = false
//                }
//            }
//        }
//    }
//    
//    func signIn() {
//        guard let rootViewController = UIApplication.shared.connectedScenes
//            .compactMap({ ($0 as? UIWindowScene)?.keyWindow?.rootViewController })
//            .first else {
//            return
//        }
//        
//        GIDSignIn.sharedInstance.signIn(
//            withPresenting: rootViewController,
//            hint: nil,
//            additionalScopes: ["https://www.googleapis.com/auth/youtube.readonly"]
//        ) { [weak self] result, error in
//            guard let self = self else { return }
//            
//            if let error = error {
//                print("Erro ao fazer login:", error.localizedDescription)
//                return
//            }
//            
//            guard let user = result?.user else {
//                print("Usuário não retornado")
//                return
//            }
//            
//            self.refreshToken(for: user)
//            self.isSignedIn = true
//            updatePermissionStatus(.allowed)
//        }
//    }
//    
//    
//    private func refreshToken(for user: GIDGoogleUser) {
//        user.refreshTokensIfNeeded { [weak self] user, error in
//            guard let self = self else { return }
//            
//            if let error = error {
//                print("Erro ao atualizar token:", error.localizedDescription)
//                self.isSignedIn = false
//                return
//            }
//            
//            if let token = user?.accessToken.tokenString {
//                self.accessToken = token
//                saveYoutubeAccessToken(token)
//            }
//        }
//    }
//    
//    func signOut() {
//        GIDSignIn.sharedInstance.signOut()
//        self.isSignedIn = false
//        self.accessToken = nil
//        KeychainHelper.shared.delete(service: "youtube", account: "youtubeAccessToken")
//    }
//    
//    
//    
//    func fetchYouTubeChannelInfo() {
//        guard let token = UserDefaults.standard.string(forKey: "youtubeAccessToken") else {
//            print("Nenhum access token disponível")
//            return
//        }
//        
//        let url = URL(string: "https://www.googleapis.com/youtube/v3/channels?part=snippet,statistics&mine=true")!
//        var request = URLRequest(url: url)
//        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
//        
//        URLSession.shared.dataTask(with: request) { data, _, error in
//            
//            if let error = error {
//                print("Erro na requisição:", error.localizedDescription)
//                return
//            }
//            
//            if data == nil {
//                print("Nenhum dado recebido")
//                return
//            }
//            
//        }.resume()
//    }
//    
//    func fetchAllSubscriptions(pageToken: String? = nil, completion: @escaping ([Channel]) -> Void) {
//        guard let token = UserDefaults.standard.string(forKey: "youtubeAccessToken") else {
//            print("Nenhum token de acesso disponível")
//            completion([])
//            return
//        }
//        
//        var urlString = "https://www.googleapis.com/youtube/v3/subscriptions?part=snippet&mine=true&maxResults=10"
//        if let pageToken = pageToken {
//            urlString += "&pageToken=\(pageToken)"
//        }
//        
//        guard let url = URL(string: urlString) else {
//            completion([])
//            return
//        }
//        
//        var request = URLRequest(url: url)
//        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
//        
//        URLSession.shared.dataTask(with: request) { data, _, error in
//            if let error = error {
//                print("Erro:", error.localizedDescription)
//                completion([])
//                return
//            }
//            
//            guard let data = data else {
//                completion([])
//                return
//            }
//            
//            do {
//                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
//                   let items = json["items"] as? [[String: Any]] {
//                    
//                    let channels: [Channel] = items.compactMap { item in
//                        guard let snippet = item["snippet"] as? [String: Any] else { return nil }
//                        let name = snippet["title"] as? String
//                        let thumbnails = (snippet["thumbnails"] as? [String: Any])?["default"] as? [String: Any]
//                        let icon = thumbnails?["url"] as? String
//                        return Channel(name: name, icon: icon)
//                    }
//                    
//                    DispatchQueue.main.async {
//                        completion(channels)
//                    }
//                    
//                } else {
//                    completion([])
//                }
//            } catch {
//                print("Erro ao parsear JSON:", error)
//                completion([])
//            }
//        }.resume()
//    }
//    
//    
//    
//    func fetchLikedVideos(pageToken: String? = nil, completion: @escaping ([Video]) -> Void) {
//        guard let token = UserDefaults.standard.string(forKey: "youtubeAccessToken") else {
//            print("Nenhum token de acesso disponível")
//            completion([])
//            return
//        }
//        
//        var urlString = "https://www.googleapis.com/youtube/v3/playlistItems?part=snippet,contentDetails&playlistId=LL&maxResults=10"
//        if let pageToken = pageToken {
//            urlString += "&pageToken=\(pageToken)"
//        }
//        
//        guard let url = URL(string: urlString) else {
//            completion([])
//            return
//        }
//        
//        var request = URLRequest(url: url)
//        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
//        
//        URLSession.shared.dataTask(with: request) { data, _, error in
//            if let error = error {
//                print("Erro:", error.localizedDescription)
//                completion([])
//                return
//            }
//            
//            guard let data = data else {
//                completion([])
//                return
//            }
//            
//            do {
//                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
//                   let items = json["items"] as? [[String: Any]] {
//                    
//                    let videos: [Video] = items.compactMap { item in
//                        guard let snippet = item["snippet"] as? [String: Any] else { return nil }
//                        
//                        let title = snippet["title"] as? String
//                        let description = snippet["description"] as? String
//                        let channelTitle = snippet["channelTitle"] as? String
//                        
//                        let thumbnails = snippet["thumbnails"] as? [String: Any]
//                        let defaultThumb = (thumbnails?["medium"] ?? thumbnails?["default"]) as? [String: Any]
//                        let thumbnailURL = defaultThumb?["url"] as? String
//                        
//                        let channel = Channel(name: channelTitle, icon: nil)
//                        
//                        return Video(title: title,
//                                     channel: channel,
//                                     thumbnail: thumbnailURL,
//                                     description: description)
//                    }
//                    
//                    DispatchQueue.main.async {
//                        completion(videos)
//                    }
//                } else {
//                    DispatchQueue.main.async {
//                        completion([])
//                    }
//                }
//            } catch {
//                print("Erro ao parsear JSON:", error)
//                DispatchQueue.main.async {
//                    completion([])
//                }
//            }
//        }.resume()
//    }
//    
//    private func saveYoutubeAccessToken(_ youtubeToken: String) {
//        
//        if let data = youtubeToken.data(using: .utf8) {
//            KeychainHelper.shared.save(data, service: "youtube", account: "userToken")
//            if let userIdData = KeychainHelper.shared.read(service: "youtube", account: "userToken"),
//               let userId = String(data: userIdData, encoding: .utf8) {
//                print(userId)
//            }
//        }
//        
//        let recordID = CKRecord.ID(recordName: userId)
//        
//        CloudKitService.shared.update(recordID: recordID, modify: { record in
//            record["youtubeToken"] = youtubeToken as CKRecordValue
//            
//        }) { result in
//            switch result {
//            case .success:
//                print("Token do Youtube salvo com sucesso!")
//            case .failure(let error):
//                print("Erro ao salvar Token do Youtube: \(error)")
//            }
//        }
//        
//    }
//    
//    func logout() {
//        KeychainHelper.shared.delete(service: "youtube", account: "youtubeAccessToken")
//        KeychainHelper.shared.delete(service: "youtube", account: "youtubeRefreshToken")
//        
//        GIDSignIn.sharedInstance.signOut()
//        
//        print("Usuário desconectado do YouTube e tokens removidos")
//    }
//    
//    private func updatePermissionStatus(_ status: PermissionStatus) {
//        isVideoAuthorized = status
//        UserDefaults.standard.setPermissionStatus(status, forKey: userDefaultsKey)
//    }
//}
