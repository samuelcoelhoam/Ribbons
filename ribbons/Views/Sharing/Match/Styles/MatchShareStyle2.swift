//
//  MatchShareStyle2.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 16/10/25.
//

import SwiftUI

struct MatchShareStyle2: View {
    @EnvironmentObject var userRepository: UserRepository
    var match: Match
    
    @Binding var showStars : Bool
    @Binding var showPlays: Bool
    
    var friend: User? {
        if let user = userRepository.currentUserModel {
            return match.users.friend(of: user)
        }
        
        return nil
    }
    
    var me: User? {
        if let user = userRepository.currentUserModel {
           return match.users.user(of: user)
        }
        
        return nil
    }
    
    var myInterest: (any MediaItem)? {
        guard let me = me else { return nil }
        return match.interests.first { $0.owner?.recordID == me.recordID }
    }
    
    var friendInterest: (any MediaItem)? {
        guard let friend = friend else { return nil }
        return match.interests.first { $0.owner?.recordID == friend.recordID }
    }
    
    var body: some View {
        ZStack {
            VStack {
                VStack(spacing: 15) {
                    Text("It's a Match!")
                        .font(.rowdies(28, weight: .bold))
                        .foregroundStyle(.primaryText)
                    
                    ZStack {
                        Circle()
                            .frame(maxWidth: 200, maxHeight: 200)
                            .blur(radius: 60)
                            .foregroundStyle(.accent.opacity(0.4))
                        
                        VStack(spacing: 20) {
                            if let interest = match.interests.first {
                                GeometryReader { geometry in
                                    CoverView(size: 180, item: interest)
                                        .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                                        .scaleEffect(geometry.size.height / 200)
                                }
                                .frame(maxHeight: 150)
                            }
                            
                            
                            
                            if let name = match.interests.first?.displayName {
                                Text(name)
                                    .font(.archivo(16, weight: .semiBold))
                                    .foregroundStyle(.accent)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 10) {
                        
                        UserMatchInfo(me: me, friend: friend, myInterest: myInterest, friendInterest: friendInterest, showStars: $showStars, showPlays: $showPlays)
                            .scaleEffect(0.8)
                    }
                    
                    Spacer()
                }
                
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
                .padding(.top, 50)
                
                HStack(spacing: 1) {
                    Image(.ribbonsApp)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 30, maxHeight: 30)
                    
                    Text("Ribbons")
                        .font(.archivo(14, weight: .bold))
                        .foregroundStyle(.primaryText)
                    
                    Spacer()
                    
                    HStack {
                        Spacer()
                        if let service = match.interests.first?.service?.iconName{
                            Image(service)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 20, height: 20)
                                .padding()
                        }
                    }
                }
                .padding(.leading, 10)
            }
        }
    }
}
