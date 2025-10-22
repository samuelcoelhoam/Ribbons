//
//  MediaCardExpanded.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 29/09/25.
//

import SwiftUI
import CloudKit

struct MediaCardExpanded: View {
    @State var item: MediaItem
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    
    var isOwner: Bool {
        guard let currentUser = userRepository.currentUserModel else { return false }
        return item.owner?.recordID == currentUser.recordID
    }
    var onReply: () -> Void

    @Binding var navigateToShare: Bool
    @Binding var selectedInterest: MediaItem?
    @Binding var interestToShare: MediaItem?
    
    init(item: MediaItem, userRepository: UserRepository, exploreViewModel: ExploreViewModel, onReply: @escaping () -> Void,navigateToShare: Binding<Bool>, selectedItem:  Binding<MediaItem?>, interestToShare: Binding<MediaItem?>) {
        self.item = item
        //self._showExpanded = showExpanded
        //self._navigateToChat = navigateToChat
        self.onReply = onReply
        self._navigateToShare = navigateToShare
        self._selectedInterest = selectedItem
        self._interestToShare = interestToShare
    
    }
    
    var body: some View {
        ZStack {
            VStack(alignment: .center) {
                NavigationLink {
                     ProfileView(user: item.owner, profileViewModel: ProfileViewModel())
                 } label: {
                     UserCapsule(item: item)
                 }
                 .padding(5)
    
                 NoteView(item: $item)
                
                //Cover okay?
                CoverView(size: 180, item: item, expanded: true)
                    .padding(35)
                
                //Text
                VStack(alignment: .center, spacing: 18) {
                    
                    //Text
                    if let displayName = item.displayName, let subtitle = item.details {
                        
                        Text(displayName)
                            .foregroundStyle(.secondaryText)
                            .font(.archivo(24, weight: .medium))
                            .foregroundColor(.primary)
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                            .multilineTextAlignment(.center)
                            .padding(.bottom, -7)
                        
                        
                        Text(subtitle.joined(separator: ", "))
                            .font(.archivo(16, weight: .regular))
                            .foregroundStyle(.secondaryText)
                            .lineLimit(nil)
                            .multilineTextAlignment(.center)
                    }
                    
//                    //Playcount
//                    PlayCountView(item: item)
//                    .padding(.bottom, -15)
                    
                    //Rate -> feito
                    
                    RateView(item: $item)
                    .padding(.vertical, 50)
                }
                .padding(.top, -15)
                
                //Share Button
                
                if isOwner {
                    
                    Button {
                        interestToShare = item
                        selectedInterest = nil

                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                            navigateToShare = true
                        }
                    } label: {
                        HStack(alignment: .lastTextBaseline) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.archivo(16, weight: .bold))
                                .baselineOffset(0)
                            
                            Text("Share")
                                .font(.archivo(16, weight: .bold))
                        }
                        .foregroundStyle(.newWhite)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            Capsule()
                                .fill(Color.accent.opacity(0.8))
                        )
                    }
                } else {
                    
                    SliderButton(
                        maxWidth: .infinity,
                        background: .pinkButton.opacity(0.4),
                        borderColor: .newWhite.opacity(0.5),
                        textColor: .newWhite,
                        iconColor: .pinkButton.opacity(0.4),
                        arrowColor: .newWhite,
                        text: "Reply",
                        onEnded: { onReply() }
                    )
                    
                    
                }

            }
            .padding(.horizontal, 30)
            
            ForEach(exploreViewModel.rains) { rain in
                    Text(rain.emoji)
                        .font(.largeTitle)
                        .position(rain.origin)
                        .offset(rain.offset)
                        .opacity(rain.opacity)
                }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}
