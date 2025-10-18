//
//  MatchCardExpanded.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/10/25.
//

import SwiftUI

struct MatchCardExpanded: View {
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @State var match: Match
    
    var onReply: () -> Void
    var onShare: () -> Void
    
    // MARK: - Computed properties
    var friend: User? {
        userRepository.currentUserModel.flatMap { match.users.friend(of: $0) }
    }
    
    var me: User? {
        userRepository.currentUserModel.flatMap { match.users.user(of: $0) }
    }
    
    var myInterest: (any MediaItem)? {
        guard let me else { return nil }
        return match.interests.first { $0.owner?.recordID == me.recordID }
    }
    
    var friendInterest: (any MediaItem)? {
        guard let friend else { return nil }
        return match.interests.first { $0.owner?.recordID == friend.recordID }
    }
    
    // MARK: - View
    var body: some View {
        VStack(spacing: 40) {
            Text("It's a Match!")
                .font(.rowdies(34, weight: .bold))
                .foregroundStyle(.primaryText)
                .padding(.top, 50)
            
            // Meu item principal
            ZStack(alignment: .center) {
                Circle()
                    .foregroundStyle(.accent.opacity(0.4))
                    .blur(radius: 70)
                    .frame(maxWidth: 250, maxHeight: 300)
                    .allowsHitTesting(false)
                
                InterestCard(interest: match.interests.first)
            }
            
            // Usuários e interesses
            ZStack {
                Circle()
                    .foregroundStyle(.primaryText.opacity(0.5))
                    .blur(radius: 70)
                    .frame(maxWidth: 150, maxHeight: 200)
                    .allowsHitTesting(false)
                
                UserMatchInfo(
                    me: me,
                    friend: friend,
                    myInterest: myInterest,
                    friendInterest: friendInterest,
                    showStars: .constant(true),
                    showPlays: .constant(true)
                )
            }
            
            // MARK: - Botões
            ActionButtons(
                match: $match,
                onReply: onReply,
                onShare: onShare
            )
            .padding(.top, -10)
            .onAppear{
                print(match.interests.first?.displayName)
            }
        }
        .padding(.horizontal, 35)
    }
}
