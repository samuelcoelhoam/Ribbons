//
//  YoutubeViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 13/08/25.
//

import Foundation
import GoogleSignIn

class YoutubeViewModel: ObservableObject {
    @Published var channels: [Channel] = []
    @Published var videos: [Video] = []
    @Published var isVideoAuthorized: PermissionStatus
    private let userDefaultsKey = PermissionAccess.videoPermission
    
    init() {
        isVideoAuthorized = UserDefaults.standard.permissionStatus(forKey: userDefaultsKey)
    }
    
    
    func handleSignIn() {
        guard let rootVC = getRootViewController() else { return }
        
        let config = GIDConfiguration(
            clientID: "763155928235-fvf69c171j91t3jo8ogd63m89n1slmj6.apps.googleusercontent.com"
        )
        GIDSignIn.sharedInstance.configuration = config
        
        GIDSignIn.sharedInstance.signIn(
            withPresenting: rootVC,
            hint: nil,
            additionalScopes: ["https://www.googleapis.com/auth/youtube.readonly"]
        ) { result, error in
            guard let result = result else {
                print("Erro no login:", error?.localizedDescription ?? "desconhecido")
                return
            }
            
            let user = result.user
            let accessToken = user.accessToken.tokenString
            let refreshToken = user.refreshToken.tokenString
            
            UserDefaults.standard.set(accessToken, forKey: "youtubeAccessToken")
            UserDefaults.standard.set(refreshToken, forKey: "youtubeRefreshToken")
            
            
            print("Access Token:", accessToken)
            print("Refresh Token:", refreshToken)
            
            self.fetchYouTubeChannelInfo()
            self.updatePermissionStatus(PermissionStatus.allowed)
        }
    }
    

    func attemptAutoLogin() {
        GIDSignIn.sharedInstance.restorePreviousSignIn { user, error in
            if let user = user {
                print("Sessão restaurada:", user.profile?.name ?? "Desconhecido")
                let accessToken = user.accessToken.tokenString
                UserDefaults.standard.set(accessToken, forKey: "youtubeAccessToken")
                self.fetchYouTubeChannelInfo()
            } else {
                print("Nenhuma sessão anterior. Tentando refresh token...")
                self.refreshAccessToken { token in
                    guard let token = token else {
                        print("Nenhum refresh token válido, login necessário")
                        return
                    }
                    print("Access token renovado:", token)
                    self.fetchYouTubeChannelInfo()
                }
            }
        }
    }
    
    func refreshAccessToken(completion: @escaping (String?) -> Void) {
        guard let refreshToken = UserDefaults.standard.string(forKey: "youtubeRefreshToken") else {
            completion(nil)
            return
        }
        
        let clientID = "763155928235-fvf69c171j91t3jo8ogd63m89n1slmj6.apps.googleusercontent.com"
        let url = URL(string: "https://oauth2.googleapis.com/token")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let body = "client_id=\(clientID)&grant_type=refresh_token&refresh_token=\(refreshToken)"
        request.httpBody = body.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            guard let data = data, error == nil else {
                completion(nil)
                return
            }
            
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let newAccessToken = json["access_token"] as? String {
                UserDefaults.standard.set(newAccessToken, forKey: "youtubeAccessToken")
                completion(newAccessToken)
            } else {
                completion(nil)
            }
        }.resume()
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


    

    func logout() {
        UserDefaults.standard.removeObject(forKey: "youtubeAccessToken")
        UserDefaults.standard.removeObject(forKey: "youtubeRefreshToken")
        
        GIDSignIn.sharedInstance.signOut()
        
        print("Usuário desconectado do YouTube e tokens removidos")
    }
    
    private func updatePermissionStatus(_ status: PermissionStatus) {
        isVideoAuthorized = status
        UserDefaults.standard.setPermissionStatus(status, forKey: userDefaultsKey)
    }
}
