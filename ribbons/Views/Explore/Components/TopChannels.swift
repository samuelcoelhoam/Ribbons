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
        VStack(spacing: 12) {
            ForEach(exploreVM.channels, id: \.id) { channel in
                ChannelCard(channel: channel)
                    .padding(.horizontal)
            }
        }
        .task {
            if exploreVM.books.isEmpty {
                exploreVM.loadChannels()
            }
        }
    }
}
