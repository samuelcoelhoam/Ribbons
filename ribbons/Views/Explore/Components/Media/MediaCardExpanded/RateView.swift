//
//  RateView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 14/10/25.
//

import SwiftUI

struct RateView: View {
    @Binding var item: MediaItem
    @State var editingRating: Bool = false
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @EnvironmentObject var userRepository: UserRepository
    
    var isOwner: Bool {
        guard let currentUser = userRepository.currentUserModel else { return false }
        return item.owner?.recordID == currentUser.recordID
    }
    
    var body: some View {
        ZStack {
            
            if isOwner {
                if ((item.rate == nil) || (item.rate == 0)) || editingRating {
                    AddRateView(item: $item, editingRating: $editingRating)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 0.98)),
                            removal: .opacity
                        ))
                } else {
                    ShowRateView(item: $item, editingRating: $editingRating)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 1.02)),
                            removal: .opacity
                        ))
                }
            } else {
                if ((item.rate != nil) && (item.rate ?? 0 > 0))  {
                    ShowRateView(item: $item, editingRating: $editingRating)
                }
            }
        }
        .animation(.easeInOut(duration: 0.25), value: editingRating)
    }
}
