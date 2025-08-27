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
            
            HStack {
                Spacer()
                
                ProgressView(value: 4, total: 4)
                    .frame(width: 100)
                    .tint(.primaryText)
                    .padding(.leading, 50)
                
                Spacer()
                
                Button {
                    videoViewModel.updatePermissionStatus(.skipped)
                } label: {
                    Text("Skip")
                        .font(.archivo(14, weight: .bold))
                        .foregroundStyle(.terciaryText)
                }
                .padding(.trailing, 25)
            }
            .frame(maxWidth: .infinity)
            
            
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
