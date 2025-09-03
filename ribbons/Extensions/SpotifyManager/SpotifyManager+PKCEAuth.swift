//
//  SpotifyManager+PKCEAuth.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 07/08/25.
//

import Foundation
import CryptoKit

extension SpotifyManager {
    
    func generateCodeVerifier(length: Int) -> String {
        let possible = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
        let possibleChars = Array(possible)
        var randomString = ""
        
        for _ in 0..<length {
            let randomByte = UInt8.random(in: 0..<UInt8.max)
            let index = Int(randomByte) % possibleChars.count
            randomString.append(possibleChars[index])
        }
        
        print(randomString)
        
        return randomString
    }
    
    func sha256(_ input: String) -> Data {
        let inputData = Data(input.utf8)
        let hashed = SHA256.hash(data: inputData)
        return Data(hashed)
    }
    
    func base64Encoder(_ data: Data) -> String {
        var base64 = data.base64EncodedString()
        base64 = base64
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
        
        return base64
    }
    
    func generateCodeChallenge(_ codeVerifier: String) -> String{
        let hashed = sha256(codeVerifier)
        let codeChallenge = base64Encoder(hashed)
        
        return codeChallenge
    }
    
    func startSpotifyAuthentication(codeVerifier: String, codeChallenge: String) {
        let clientId = APIConstants.clientID
        let redirectUri = spotifyRedirectURL
        let scope = APIConstants.scopes
        let userDefaultsMusicService = ConnectedServices.musicService
        
        
        UserDefaults.standard.set(codeVerifier, forKey: "code_verifier")
        
        var components = URLComponents(string: "https://accounts.spotify.com/authorize")!
        components.queryItems = [
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "client_id", value: clientId),
            URLQueryItem(name: "scope", value: scope),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "code_challenge", value: codeChallenge),
            URLQueryItem(name: "redirect_uri", value: redirectUri.absoluteString)
        ]
        
        if let url = components.url {
            UIApplication.shared.open(url)
        }
        
        UserDefaults.standard.setMusicService(.spotify, forKey: userDefaultsMusicService)
    }
    
    func getWebToken(code: String) {
        print("entrou no getwebtoken")
        
        guard let codeVerifier = UserDefaults.standard.string(forKey: "code_verifier") else {
            print("Code verifier not found")
            return
        }
        
        let url = URL(string: "https://accounts.spotify.com/api/token")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let params: [String: String] = [
            "client_id": APIConstants.clientID,
            "grant_type": "authorization_code",
            "code": code,
            "redirect_uri": spotifyRedirectURL.absoluteString,
            "code_verifier": codeVerifier
        ]
        
        let bodyString = params.map { "\($0.key)=\($0.value)" }.joined(separator: "&")
        request.httpBody = bodyString.data(using: .utf8)
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Error making request: \(error)")
                return
            }
            
            guard let data = data else {
                print("No data received")
                return
            }
            
            Task { @MainActor in
                do {
                    if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                        if let accessToken = json["access_token"] as? String {
                            UserDefaults.standard.set(accessToken, forKey: "access_token")
                            self.accessToken = accessToken
                            print("Access token atualizado")
                        }
                        if let newRefresh = json["refresh_token"] as? String {
                            UserDefaults.standard.set(newRefresh, forKey: "refresh_token")
                            self.refreshToken = newRefresh
                            print("Refresh token atualizado")
                        }
                    } else {
                        print("Invalid response: \(String(data: data, encoding: .utf8) ?? "")")
                    }
                } catch {
                    print("Failed to parse JSON: \(error)")
                }
            }
        }
        task.resume()
        UserDefaults.standard.set(true, forKey: "isAuthenticatedSpotify")
        
        print("chegou no fim no getwebtoken")
    }
    
    func getRefreshToken() async -> Bool {
        guard let refreshToken = UserDefaults.standard.string(forKey: "refresh_token") else {
            print("No refresh token found.")
            return false
        }
        
        let url = URL(string: "https://accounts.spotify.com/api/token")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let bodyParams = [
            "grant_type": "refresh_token",
            "refresh_token": refreshToken,
            "client_id": APIConstants.clientID
        ]
        
        request.httpBody = bodyParams
            .map { "\($0.key)=\($0.value)" }
            .joined(separator: "&")
            .data(using: .utf8)
        request.addValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            
            if let raw = String(data: data, encoding: .utf8) {
                print("Resposta do refresh: \(raw)")
            }
            
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                if let accessToken = json["access_token"] as? String {
                    UserDefaults.standard.set(accessToken, forKey: "access_token")
                    self.accessToken = accessToken
                    print("Access token atualizado")
                }
                if let newRefresh = json["refresh_token"] as? String {
                    UserDefaults.standard.set(newRefresh, forKey: "refresh_token")
                    self.refreshToken = accessToken
                    print("Refresh token atualizado")
                }
                return true
            }
        } catch {
            print("Refresh failed:", error)
        }
        
        return false
    }
    
    
}
