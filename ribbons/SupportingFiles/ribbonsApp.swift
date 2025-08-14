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
            YoutubeLoginScreen(videoViewModel: videoViewModel)   
                .onOpenURL { url in
                    GIDSignIn.sharedInstance.handle(url)
                }
        }
    }
}
