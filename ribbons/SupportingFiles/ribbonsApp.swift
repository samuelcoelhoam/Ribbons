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
                    if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
                       components.host == "invite",
                       let code = components.queryItems?.first(where: { $0.name == "code" })?.value {
                        print("Convite recebido com código: \(code)")
                    }
                }
        }
    }
}
