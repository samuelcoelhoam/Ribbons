//
//  InterestStatsComparision.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/10/25.
//

import SwiftUI

struct InterestStatsComparison: View {
    let myInterest: any MediaItem
    let friendInterest: any MediaItem
    @Binding var showStars: Bool
    @Binding var showPlays: Bool
    
    var body: some View {
        HStack(spacing: 15) {
            InterestStats(interest: myInterest, showStars: $showStars, showPlays:
                $showPlays)
            InterestStats(interest: friendInterest, showStars: $showStars, showPlays: $showPlays)
        }
    }
}
