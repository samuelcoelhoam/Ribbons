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
            Spacer()
            Text("Connect your platforms and see what friends are enjoying")
                .font(.archivo(14, weight: .regular))
                .foregroundStyle(.terciaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 50)
                .padding(.vertical)
                .accessibilityLabel("Connect your platforms and see what friends are enjoying")

            HStack(spacing: 8) {
                ForEach(services, id: \.id) { service in
                    Image(service.iconName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 25).fill(.white.opacity(0.3)))
                        .overlay(RoundedRectangle(cornerRadius: 25).stroke(.white, lineWidth: 1))
                        .accessibilityLabel("\(service.displayName) platform icon")
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Available streaming platforms: \(services.map { $0.displayName }.joined(separator: ", "))")
            
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding()
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Empty feed")
        .accessibilityHint("Connect to streaming platforms to see content from friends")
    }
}
