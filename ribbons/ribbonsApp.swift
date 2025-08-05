//
//  ribbonsApp.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 01/08/25.
//

import SwiftUI
import MusicKit

@main
struct ribbonsApp: App {
    @State private var isMusicAuthorized = false
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    Task {
                        await requestMusicAuthorization()
                    }
                }
        }
    }
    
    private func requestMusicAuthorization() async {
        let status = await MusicAuthorization.request()
        
        switch status {
        case .authorized:
            isMusicAuthorized = true
            print("Apple Music autorizado!")
        case .notDetermined:
            print("Apple Music Authorization: Not determined")
        case .restricted:
            print("Apple Music Authorization: Restricted")
        case .denied:
            print("Apple Music Authorization: Denied")
        @unknown default:
            print("Apple Music Authorization: Unknown case")
        }
    }
}
