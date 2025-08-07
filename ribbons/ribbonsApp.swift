//
//  ribbonsApp.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 01/08/25.
//
import Foundation
import SwiftUI

@main
struct ribbonsApp: App {
    
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            MusicView()
        }
    }
}
