//
//  YoutubeService.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 02/09/25.
//

import Foundation
import CloudKit
import GoogleSignIn
import os

class YoutubeService {
    
    @Published var accessToken: String? = nil
    
    let userRepository = UserRepository.shared
    
    static let shared = YoutubeService()
    
    private let log = Logger()
    
    public func fetchLikedVideos(pageToken: String? = nil, completion: @escaping ([Video]) -> Void) {
        guard let tokenData = KeychainHelper.shared.read(service: "youtube", account: "userToken"),
              let token = String(data: tokenData, encoding: .utf8) else {
            print("Nenhum token de acesso disponível no Keychain")
            completion([])
            return
        }
        
        var urlString = "https://www.googleapis.com/youtube/v3/playlistItems?part=snippet&playlistId=LL&maxResults=10"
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
                    
                    let videoIds: [String] = items.compactMap { item in
                        guard let snippet = item["snippet"] as? [String: Any],
                              let resource = snippet["resourceId"] as? [String: Any],
                              let videoId = resource["videoId"] as? String else {
                            return nil
                        }
                        return videoId
                    }
                    
                    guard !videoIds.isEmpty else {
                        DispatchQueue.main.async { completion([]) }
                        return
                    }
                    
                    
                    self.fetchVideoDetails(videoIds: videoIds, token: token, completion: completion)
                    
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
    
    private func fetchVideoDetails(videoIds: [String], token: String, completion: @escaping ([Video]) -> Void) {
        let ids = videoIds.joined(separator: ",")
        let urlString = "https://www.googleapis.com/youtube/v3/videos?part=snippet&id=\(ids)"
        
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
                        guard let snippet = item["snippet"] as? [String: Any],
                              let videoId = item["id"] as? String else { return nil }
                        
                        let title = snippet["title"] as? String
                        let description = snippet["description"] as? String
                        let channelTitle = snippet["channelTitle"] as? String
                        let channelId = snippet["channelId"] as? String
                        let thumbnails = snippet["thumbnails"] as? [String: Any]
                        let defaultThumb = (thumbnails?["medium"] ?? thumbnails?["high"]) as? [String: Any]
                        let thumbnailURL = defaultThumb?["url"] as? String
                        
                        let channel = Channel(id: channelId ?? UUID().uuidString,
                                              name: channelTitle,
                                              icon: nil,
                                              service: .youtube)
                        
                        return Video(id: videoId,
                                     title: title,
                                     channel: channel,
                                     thumbnail: thumbnailURL,
                                     description: description,
                                     service: .youtube)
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

    
    public func fetchAllSubscriptions(pageToken: String? = nil, completion: @escaping ([Channel]) -> Void) {

        guard let tokenData = KeychainHelper.shared.read(service: "youtube", account: "userToken"),
              let token = String(data: tokenData, encoding: .utf8) else {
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

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion([])
                return
            }

            guard let data = data else {
                completion([])
                return
            }

            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    if let items = json["items"] as? [[String: Any]] {

                        let channels: [Channel] = items.compactMap { item in
                            guard let snippet = item["snippet"] as? [String: Any],
                                  let resource = snippet["resourceId"] as? [String: Any],
                                  let channelId = resource["channelId"] as? String else {
                                return nil
                            }

                            let name = snippet["title"] as? String
                            let thumbnails = (snippet["thumbnails"] as? [String: Any])?["high"] as? [String: Any]
                            let icon = thumbnails?["url"] as? String

                            return Channel(
                                id: channelId,
                                name: name,
                                icon: icon,
                                service: .youtube
                            )
                        }

                        DispatchQueue.main.async {
                            completion(channels)
                        }
                    } else {
                        DispatchQueue.main.async {
                            completion([])
                        }
                    }
                } else {
                    DispatchQueue.main.async {
                        completion([])
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    completion([])
                }
            }
        }.resume()
    }

    
    public func fetchYouTubeChannelInfo() {
        guard let tokenData = KeychainHelper.shared.read(service: "youtube", account: "userToken"),
              let token = String(data: tokenData, encoding: .utf8) else {
            print("Nenhum token de acesso disponível no Keychain")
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
    
    
    public func refreshToken(for user: GIDGoogleUser) {
        user.refreshTokensIfNeeded { [weak self] user, error in
            guard let self = self else { return }
            
            if let error = error {
                print("Erro ao atualizar token:", error.localizedDescription)
                return
            }
            
            if let token = user?.accessToken.tokenString {
                self.accessToken = token
                saveYoutubeAccessToken(token)
            }
        }
    }
    
    public func saveYoutubeAccessToken(_ youtubeToken: String) {
        
        if let data = youtubeToken.data(using: .utf8) {
            KeychainHelper.shared.save(data, service: "youtube", account: "userToken")
            if let userIdData = KeychainHelper.shared.read(service: "youtube", account: "userToken"),
               let userId = String(data: userIdData, encoding: .utf8) {
                print(userId)
            }
        }
        
        if let id = userRepository.currentUserModel?.userId {
            let recordID = CKRecord.ID(recordName: id)
            
            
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
        
    }
    
}


