//
//  MediaCardMedium.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/10/25.
//

import SwiftUI

struct MediaCardMedium: View {
    @State var item: MediaItem
    @EnvironmentObject var userRepository: UserRepository
    var onReply: () -> Void

    var body: some View {
        
            VStack(spacing: 10) {
                    NavigationLink {
                        ProfileView(user: item.owner, profileViewModel: ProfileViewModel())
                    } label: {
                        UserCapsule(item: item)
                    }
                
                    NoteView(item: $item)
                        
                    CoverView(size: 140, item: item)
                
                    
                    if let name = item.displayName, let details = item.details {
                        
                        Text(name)
                            .font(.archivo(18, weight: .medium))
                            .foregroundStyle(.secondaryText)
                        
                        Text(details.joined(separator: ", "))
                            .font(.archivo(14, weight: .regular))
                            .foregroundStyle(.secondaryText)
                        
                        Spacer()
                        
//                        //playcount
//                        PlayCountView(item: item, fontSize: 12)
//                        .padding(5)
                        
                        
                        //ajustar
                        SliderButton(
                            background: .pinkButton.opacity(0.4),
                            borderColor: .newWhite.opacity(0.5),
                            textColor: .newWhite,
                            iconColor: .pinkButton.opacity(0.4),
                            arrowColor: .newWhite,
                            text: "Reply",
                            onEnded: { onReply() }
                        )
                        .padding(.bottom, 10)
                    }
                
            }
            .padding(.horizontal, 30)
        }
}
