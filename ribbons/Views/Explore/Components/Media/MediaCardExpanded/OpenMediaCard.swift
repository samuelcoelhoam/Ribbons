//
//  OpenMediaCard.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/10/25.
//

import SwiftUI

struct OpenMediaCard: View {
    @State var item: MediaItem
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    
    @Binding var selectedItem: (any MediaItem)?
    @Binding var interestToShare: (any MediaItem)?
    @Binding var navigateToShare: Bool
    var onReply: () -> Void

    var isOwner: Bool {
        guard let currentUser = userRepository.currentUserModel else { return false }
        return item.owner?.recordID == currentUser.recordID
    }
    
    var hasRate: Bool {
        return (item.rate != nil) && (item.rate ?? 0 > 0)
    }
    
    var body: some View {
        Group {
            if isOwner || hasRate {
                MediaCardExpanded(item: item, userRepository: userRepository, exploreViewModel: exploreViewModel, onReply: onReply, navigateToShare: $navigateToShare, selectedItem: $selectedItem, interestToShare: $interestToShare)
            } else {
                MediaCardMedium(item: item, onReply: onReply)
                    .padding(.top, 15)
            }
        }
        .presentationDetents(detents)
        .presentationBackground(.thinMaterial)
        .presentationDragIndicator(.visible)
    }
    
    private var detents: Set<PresentationDetent> {
        if isOwner {
            return [.large]
        } else {
            return hasRate ? [.large] : [.medium]
        }
    }
}
