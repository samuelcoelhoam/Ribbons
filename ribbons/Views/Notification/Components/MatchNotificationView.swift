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
                    }
                    
                    if let profilePic2 = match.match.users.last?.profilePic {
                        Image(uiImage: profilePic2)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 50, height: 50)
                            .clipShape(Circle())
                    }
                }
                .padding(.leading, 4)
                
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
            }

        }
        .padding(.leading)
        .padding(.vertical, 12)
    }
}
