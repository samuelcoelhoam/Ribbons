//
//  YoutubePermissionView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 14/08/25.
//

import SwiftUI
import GoogleSignIn
import UIKit

struct YoutubePermissionView: View {
    @ObservedObject var videoViewModel: YoutubeViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            Text("YouTube Login")
                .font(.headline)
            
            if videoViewModel.isSignedIn {
                Text("Você ta logado")
                    .foregroundColor(.green)
                
                Button {
                    videoViewModel.signOut()
                } label: {
                    Text("Log out")
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
            } else {
                Text("Você não ta logado")
                    .foregroundColor(.secondary)
                
                Button {
                    videoViewModel.signIn()
                } label: {
                    Text("Log in com Google")
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
            }
        }
        .padding()
        .onAppear {
            videoViewModel.attemptAutoLogin()
        }
    }
}

func getRootViewController() -> UIViewController? {
    if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
        if let window = scene.windows.first(where: { $0.isKeyWindow }) {
            return window.rootViewController
        }
    }
    return nil
}
