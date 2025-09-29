//
//  MatchNotificationView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 19/09/25.
//

import SwiftUI
import CloudKit

struct MatchNotificationView: View {
    @EnvironmentObject var matchService: MatchService
    @EnvironmentObject var userRepository: UserRepository
    let match: MatchNotification
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            HStack(alignment: .top, spacing: 16) {
                // MARK: - Match Profile Images
                HStack(spacing: -25) {
                    if let profilePic1 = match.match.users.first?.profilePic {
                        Image(uiImage: profilePic1)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 50, height: 50)
                            .clipShape(Circle())
                            .alignmentGuide(.top) { d in d[.top] }
                            .accessibilityHidden(true)
                    }
                    
                    if let profilePic2 = match.match.users.last?.profilePic {
                        Image(uiImage: profilePic2)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 50, height: 50)
                            .clipShape(Circle())
                            .accessibilityHidden(true)
                    }
                }
                .padding(.leading, 4)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Profile pictures of you and your friend")
                
                // MARK: - Texto
                if let friendName = match.friend.name, let interestName = match.match.interests.first?.displayName {
                    Text("**You** and **\(friendName)** matched on ")
                        .font(.archivo(16, weight: .regular))
                        .foregroundStyle(.secondaryText)
                    + Text("**\(interestName)**")
                        .foregroundStyle(.accent)
                        .font(.archivo(16, weight: .regular))
                }
                
                Spacer()
                
                Text(match.createdAt.timeAgoDisplay())
                    .font(.archivo(12, weight: .regular))
                    .foregroundStyle(.secondaryText)
                    .padding(.trailing, 16)
                    .padding(.bottom, 4)
                    .accessibilityLabel("Time: \(match.createdAt.timeAgoDisplay())")
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(createAccessibilityLabel())

        }
        .padding(.leading)
        .padding(.vertical, 12)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Match notification")
        .accessibilityHint("You and a friend have a common interest")
    }
    
    private func createAccessibilityLabel() -> String {
        var label = "Match notification. "
        
        if let friendName = match.friend.name, let interestName = match.match.interests.first?.displayName {
            label += "You and \(friendName) matched on \(interestName). "
        }
        
        label += "Time: \(match.createdAt.timeAgoDisplay())"
        
        return label
    }
}
