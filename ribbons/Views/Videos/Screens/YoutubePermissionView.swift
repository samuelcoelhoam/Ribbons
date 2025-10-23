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
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack(spacing: 12) {
                        HStack {
                            Spacer()
                            
                            ProgressView(value: 2, total: 4)
                                .frame(width: 100)
                                .tint(.primaryText)
                            
                            Spacer()
                            
                            Button {
                                videoViewModel.updatePermissionStatus(.skipped)
                            } label: {
                                Text("Skip")
                                    .font(.archivo(16, weight: .medium))
                                    .foregroundStyle(.terciaryText)
                            }
                            .padding(.leading, -25)
                        }
                        .frame(maxWidth: .infinity)
                        
                        // Título
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Connect what \nyou watch")
                                .font(.rowdies(38, weight: .bold))
                                .foregroundColor(.primaryText)
                                .multilineTextAlignment(.leading)
                                .lineLimit(nil)
                                .fixedSize(horizontal: false, vertical: true)
                            
                            Text("Connect your service and share with friends the channels you follow and what you’re enjoying right now.")
                                .font(.archivo(16, weight: .medium))
                                .foregroundColor(.terciaryText)
                                .padding(.trailing, 20)
                                .lineLimit(nil)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .multilineTextAlignment(.leading)
                        .padding(.top, 20)
                        
                        YoutubeTrackView()
                            .padding(.top, 75)
                        
                        VStack {
                            HStack {
                                Button {
                                    videoViewModel.signIn()
                                } label: {
                                    ConnectButton(platform: "youtube", size: 32)
                                }
                            }
                            
                            
                            Button {
                                videoViewModel.updatePermissionStatus(.denied)
                            } label: {
                                Text("I don't use")
                                    .font(.archivo(16, weight: .semiBold))
                                    .foregroundStyle(.secondaryText)
                            }
                            .padding()
                            
                        }
                    }
                    .padding(.top, 40)
                    .padding(.horizontal, 36)
                }
            }
            .background {
                Image(.backgrounSecondary)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }
            
        }
        .onAppear {
            videoViewModel.attemptAutoLogin()
        }
    }
}
