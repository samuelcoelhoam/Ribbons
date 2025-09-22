//
//  ExploreFeedView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/09/25.
//

import SwiftUI

struct FeedSection: View {
    @Binding var selectedCategory: MediaCategory?
    var services: [Service]

    @EnvironmentObject var exploreViewModel: ExploreViewModel

    var body: some View {
        if !exploreViewModel.allMedia.isEmpty {
            if let category = selectedCategory {
                FilterView(category: category)
            } else {
                FeedView()
            }
        } else {
            EmptyFeedView(services: services)
        }
    }
}

struct EmptyFeedView: View {
    var services: [Service]

    var body: some View {
        VStack(alignment: .center) {
            Text("Connect your platforms and see what friends are enjoying")
                .font(.archivo(14, weight: .regular))
                .foregroundStyle(.terciaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 50)
                .padding(.vertical)

            HStack(spacing: 8) {
                ForEach(services, id: \.id) { service in
                    Image(service.iconName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 30).fill(.white.opacity(0.3)))
                        .overlay(RoundedRectangle(cornerRadius: 30).stroke(.white, lineWidth: 1))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding()
    }
}
