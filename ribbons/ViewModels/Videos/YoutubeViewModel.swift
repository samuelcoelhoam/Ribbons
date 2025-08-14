//
//  YoutubeViewModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 13/08/25.
//

import Foundation
import GoogleSignIn

class YoutubeViewModel: ObservableObject {
    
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
    
    func fetchAllSubscriptions(pageToken: String? = nil) {
        guard let token = UserDefaults.standard.string(forKey: "youtubeAccessToken") else {
            print("Nenhum token de acesso disponível")
            return
        }

        var urlString = "https://www.googleapis.com/youtube/v3/subscriptions?part=snippet&mine=true&maxResults=10"
        if let pageToken = pageToken {
            urlString += "&pageToken=\(pageToken)"
        }
        
        guard let url = URL(string: urlString) else { return }
        
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Erro:", error.localizedDescription)
                return
            }
            
            guard let data = data else { return }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    if let items = json["items"] as? [[String: Any]] {
                        for item in items {
                            if let snippet = item["snippet"] as? [String: Any],
                               let title = snippet["title"] as? String {
                                print("Inscrito em:", title)
                            }
                        }
                    }
                    
                    if let nextPageToken = json["nextPageToken"] as? String {
                        self.fetchAllSubscriptions(pageToken: nextPageToken)
                    }
                }
            } catch {
                print("Erro ao parsear JSON:", error)
            }
        }.resume()
    }
    
    func fetchLikedVideos(pageToken: String? = nil) {
        guard let token = UserDefaults.standard.string(forKey: "youtubeAccessToken") else {
            print("Nenhum token de acesso disponível")
            return
        }

        var urlString = "https://www.googleapis.com/youtube/v3/playlistItems?part=snippet,contentDetails&playlistId=LL&maxResults=10"
        if let pageToken = pageToken {
            urlString += "&pageToken=\(pageToken)"
        }
        
        guard let url = URL(string: urlString) else { return }
        
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Erro:", error.localizedDescription)
                return
            }
            
            guard let data = data else { return }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    if let items = json["items"] as? [[String: Any]] {
                        for item in items {
                            if let snippet = item["snippet"] as? [String: Any],
                               let title = snippet["title"] as? String {
                                print("Vídeo curtido:", title)
                            }
                        }
                    }
                }
            } catch {
                print("Erro ao parsear JSON:", error)
            }
        }.resume()
    }

    

    func logout() {
        UserDefaults.standard.removeObject(forKey: "youtubeAccessToken")
        UserDefaults.standard.removeObject(forKey: "youtubeRefreshToken")
        
        GIDSignIn.sharedInstance.signOut()
        
        print("Usuário desconectado do YouTube e tokens removidos")
    }
    
    
    
}
