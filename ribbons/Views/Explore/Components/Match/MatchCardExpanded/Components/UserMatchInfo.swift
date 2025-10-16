//
//  UserMatchInfo.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/10/25.
//

import SwiftUI

struct UserMatchInfo: View {
    let me: User?
    let friend: User?
    let myInterest: (any MediaItem)?
    let friendInterest: (any MediaItem)?
    
    @Binding var showStars: Bool
    @Binding var showPlays: Bool
    
    var body: some View {
        VStack(spacing: 15) {
            if let nameFR = friend?.name {
                MatchDescription(friendName: nameFR)
            }
            
            if let userProfilePic = me?.profilePic, let friendProfilePic = friend?.profilePic {
                ProfileImages(
                    userProfilePic: userProfilePic,
                    friendProfilePic: friendProfilePic
                )
            }
            
            if let myInterest = myInterest, let friendInterest = friendInterest {
                InterestStatsComparison(
                    myInterest: myInterest,
                    friendInterest: friendInterest,
                    showStars: $showStars,
                    showPlays: $showPlays
                )
            }
        }
    }
}
