//
//  YoutubeLoginScreen.swift
//  Ribbons
//

import SwiftUI
import GoogleSignIn
import UIKit

struct YoutubeLoginScreen: View {
    @ObservedObject var videoViewModel: YoutubeViewModel
    
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Login with Google (YouTube)")
                .font(.headline)
            
            Button {
                videoViewModel.handleSignIn()
            } label: {
                Text("Log in")
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            
            Button {
                videoViewModel.logout()
            } label: {
                Text("Log out")
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            
            Button {
                videoViewModel.fetchAllSubscriptions()
            } label: {
                Text("Fetch Subscriptions Info")
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            
            Button {
                videoViewModel.fetchLikedVideos()
            } label: {
                Text("Fetch Liked Videos Info")
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(10)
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

#Preview {
    YoutubeLoginScreen(videoViewModel: YoutubeViewModel())
}
