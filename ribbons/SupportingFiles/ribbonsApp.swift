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

    var body: some Scene {
        WindowGroup {
            RootView()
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
            UserDefaults.standard.set(true, forKey: "isInvitedByFriend")
            UserDefaults.standard.set(username, forKey: "invitingFriend")
        }
    }
    
    private func registerForPushNotifications() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            print("Permissão: \(granted)")
            guard granted else { return }
            DispatchQueue.main.async {
                UIApplication.shared.registerForRemoteNotifications()
            }
        }
    }
}
