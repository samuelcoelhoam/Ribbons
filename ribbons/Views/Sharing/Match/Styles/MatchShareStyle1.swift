//
//  MatchShareStyle1.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 16/10/25.
//

import SwiftUI
import CloudKit

struct MatchShareStyle1: View {
    @EnvironmentObject var userRepository: UserRepository
    var match: Match
    @Binding var showStars: Bool
    
    var friend: User? {
        if let user = userRepository.currentUserModel {
            return match.users.friend(of: user)
        }
        
        return nil
    }
    
    var body: some View {
        ZStack {
            if showStars {
                CircleIcon(image: Image(.ribbon))
                    .foregroundStyle(.accent.opacity(0.7))
                    .frame(width: 40, height: 40)
                    .offset(x: -120, y: -30)
                    .blur(radius: 0.5)
                    .transition(.opacity.combined(with: .scale))
                
                CircleIcon(image: Image(.ribbon))
                    .foregroundStyle(.accent.opacity(0.7))
                    .frame(width: 40, height: 40)
                    .offset(x: -100, y: 120)
                    .blur(radius: 0.5)
                    .transition(.opacity.combined(with: .scale))
                
                CircleIcon(image: Image(.ribbon))
                    .foregroundStyle(.accent.opacity(0.7))
                    .frame(width: 40, height: 40)
                    .offset(x: 100, y: -90)
                    .blur(radius: 0.5)
                    .transition(.opacity.combined(with: .scale))
                
                CircleIcon(image: Image(.ribbon))
                    .foregroundStyle(.accent.opacity(0.7))
                    .frame(width: 40, height: 40)
                    .offset(x: 100, y: 160)
                    .blur(radius: 0.5)
                    .transition(.opacity.combined(with: .scale))
                
            }
            
            VStack(spacing: 15) {
                Text("It's a Match!")
                    .font(.rowdies(28, weight: .bold))
                    .foregroundStyle(.accent)
                    .padding(.bottom, 30)
                
                ZStack {
                    Circle()
                        .frame(maxWidth: 200, maxHeight: 200)
                        .blur(radius: 60)
                        .foregroundStyle(.accent.opacity(0.4))
                    
                    
                    VStack{
                        if let pic = match.users.first?.profilePic {
                            Image(uiImage: pic)
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: 100, maxHeight: 100)
                                .clipShape(RoundedRectangle(cornerRadius: 25))
                                .padding(10)
                                .background(
                                    RoundedRectangle(cornerRadius: 25)
                                        .fill(.white.opacity(0.6))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 25)
                                        .stroke(.white, lineWidth: 1)
                                )
                                .rotationEffect(.degrees(-15))
                                .offset(x: -60)
                                .transition(.move(edge: .leading).combined(with: .opacity))
                        }
                        
                        if let pic3 = match.users.last?.profilePic {
                            Image(uiImage: pic3)
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: 100, maxHeight: 100)
                                .clipShape(RoundedRectangle(cornerRadius: 25))
                                .padding(10)
                                .background(
                                    RoundedRectangle(cornerRadius: 25)
                                        .fill(.white.opacity(0.4))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 24)
                                        .stroke(.white, lineWidth: 1)
                                )
                                .rotationEffect(.degrees(15))
                                .offset(x: 60)
                                .transition(.move(edge: .trailing).combined(with: .opacity))
                        }
                    }
                    
                    if let interest = match.interests.first{
                        CoverView(size: 100, item: interest)
                            .transition(.scale.combined(with: .opacity))
                            .shadow(color: .black.opacity(0.2), radius: 20)
                    }
                }
                
                if let name = friend?.name {
                    (Text("Between")
                     + Text(" **me** ")
                        .foregroundStyle(.accent)
                     + Text("and")
                     + Text(" **\(name)**")
                        .foregroundStyle(.accent)
                    )
                    .font(.archivo(16))
                    .foregroundStyle(.secondaryText)
                    .padding(40)
                }
                HStack(spacing: 1) {
                    Image(.ribbonsApp)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 50, maxHeight: 50)
                    
                    Text("Ribbons")
                        .font(.archivo(16, weight: .bold))
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 20)
            .padding(.top, 50)
        }
    }
}
