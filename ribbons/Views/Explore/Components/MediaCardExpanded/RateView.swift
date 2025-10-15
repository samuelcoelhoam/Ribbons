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
    
    var body: some View {
        ZStack {
            if item.rate == nil || editingRating {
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
        }
        .animation(.easeInOut(duration: 0.25), value: editingRating)
    }
}
