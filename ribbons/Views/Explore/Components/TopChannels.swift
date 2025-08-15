//
//  TopChannels.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 14/08/25.
//

import Foundation
import SwiftUI

struct TopChannels: View {
    @StateObject var exploreVM = ExploreViewModel()
    
    var body: some View {
        let onlyChannels = exploreVM.media.compactMap { $0 as? Channel }
        VStack(spacing: 12) {
            ForEach(onlyChannels, id: \.id) { channel in
                ChannelCard(channel: channel)
                    .padding(.horizontal)
            }
        }
        .task {
            exploreVM.loadChannels()
        }
    }
}
