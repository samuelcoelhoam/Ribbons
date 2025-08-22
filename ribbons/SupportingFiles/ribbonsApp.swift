//
//  ribbonsApp.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 01/08/25.
//
import Foundation
import SwiftUI
import MusicKit
import GoogleSignIn

@main
struct ribbonsApp: App {
    
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var musicViewModel = MusicViewModel()
    @StateObject private var videoViewModel = YoutubeViewModel()

    var body: some Scene {
        WindowGroup {
            PermissionsView()
                .onOpenURL { url in
                    handleDeeplink(url: url)
                }
        }
    }
    
    //TODO: ADJUST LATER TO INICIATE A FRIENDSHIP BASED ON THE USERNAME
    func handleDeeplink(url: URL) {
        print("Recebi Universal Link:", url.absoluteString)
        
        if url.pathComponents.contains("invite"),
           let username = url.pathComponents.last {
            print("Convite enviado por:", username)
        }
    }
}
