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
            AddFriendsView()
        }
    }
}
