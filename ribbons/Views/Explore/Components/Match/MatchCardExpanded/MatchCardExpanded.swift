//
//  MatchCardExpanded.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/10/25.
//

import SwiftUI

struct MatchCardExpanded: View {
    let chatService = ChatService.shared
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @State var match: Match
    @Binding var showExpanded: Bool
    @State private var targetChat: Chat?
    @StateObject var matchContext = MatchChatContext()
    @State var currentUserId: String
    @State var otherUser: User
    @Binding var navigateToChat: Bool
    @Binding var navigateToShare: Bool
    @Binding var matchToShare: Match?
    @Binding var selectedMatch: Match?
    
    // MARK: - Computed properties
    
    var friend: User? {
        if let model = userRepository.currentUserModel {
            return match.users.friend(of: model)
        }
        else {
            return nil
        }
    }
    
    var me: User? {
        if let model = userRepository.currentUserModel {
            return match.users.user(of: model)
        } else {
            return nil
        }
    }
    
    var myInterest: (any MediaItem)? {
        guard let me = me else { return nil }
        return match.interests.first { $0.owner?.recordID == me.recordID }
    }
    
    var friendInterest: (any MediaItem)? {
        guard let friend = friend else { return nil }
        return match.interests.first { $0.owner?.recordID == friend.recordID }
    }
    
    init(match: Match, userRepository: UserRepository, showExpanded: Binding<Bool>, navigateToChat: Binding<Bool>, navigateToShare: Binding<Bool>, selectedMatch: Binding<Match?>, matchToShare: Binding<Match?>) {
        self.match = match
        self._showExpanded = showExpanded
        self._navigateToChat = navigateToChat
        self._navigateToShare = navigateToShare
        let currentUserId = userRepository.currentUser?.recordID.recordName ?? ""
        self.currentUserId = currentUserId
        self.otherUser = match.users.first(where: { $0.recordID.recordName != currentUserId })!
        self._selectedMatch = selectedMatch
        self._matchToShare = matchToShare
    }
    
    // MARK: - View
    
    var body: some View {
        VStack(spacing: 40) {
            Text("It's a Match!")
                .font(.rowdies(34, weight: .bold))
                .foregroundStyle(.primaryText)
                .padding(.top, 50)
            
            ZStack(alignment: .center) {
                Circle()
                    .foregroundStyle(.accent.opacity(0.4))
                    .blur(radius: 70)
                    .frame(maxWidth: 250, maxHeight: 300)
                    .allowsHitTesting(false)
                
                InterestCard(interest: myInterest)
            }
            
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
                    friendInterest: friendInterest, showStars: .constant(true), showPlays: .constant(true)
                )
            }
        
            ActionButtons(
                navigateToChat: $navigateToChat,
                showExpanded: $showExpanded,
                match: $match
            ) {
                matchToShare = match
                selectedMatch = nil

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    navigateToShare = true
                }
            }
            .padding(.top, -10)

        }
        .padding(.horizontal, 35)
    }
    
    // MARK: - Actions
    
    private func openOrCreateChat() {
        guard let currentUserId = userRepository.currentUser?.recordID.recordName,
              let otherUser = match.users.first(where: { $0.recordID.recordName != currentUserId }) else {
            return
        }

        targetChat = chatService.chats.first(where: { $0.userIds.contains(otherUser.userId) })


        showExpanded = false

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            navigateToChat = true
        }
    }

}
