//
//  MatchesSectionView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/09/25.
//

import SwiftUI

struct MatchesSectionView: View {
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @EnvironmentObject var userRepository: UserRepository

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Matches")
                .font(.archivo(24, weight: .bold))
                .foregroundStyle(.titleText)
                .padding(.horizontal)
                .accessibilityLabel("Matches Section")
                .accessibilityHint("Here you can see your matches")

            if !exploreViewModel.matches.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 0) {
                        ForEach(Array(exploreViewModel.matches.enumerated()), id: \.element.id) { index, match in
                            MatchCard(match: match, userRepository: userRepository)
                                .frame(width: UIScreen.main.bounds.width * 0.90, height: 200)
                                .padding(5)
                        }
                    }
                    .scrollTargetLayout()
                    .padding(.horizontal, 15)
                }
                .scrollTargetBehavior(.viewAligned)
                .scrollBounceBehavior(.basedOnSize)
            } else {
                EmptyMatchesView()
            }
        }
    }
}

struct EmptyMatchesView: View {
    var body: some View {
        VStack(alignment: .center) {
            Text("When someone has an affinity with you, matches will appear here")
                .font(.archivo(14, weight: .regular))
                .foregroundStyle(.terciaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 50)
                .padding(.vertical)

            NavigationLink {
                AddFriendsView()
            } label: {
                HStack {
                    Image(systemName: "person.3.fill")
                        .foregroundStyle(.primaryText)

                    Text("Add Friend")
                        .font(.archivo(16, weight: .bold))
                        .foregroundStyle(.primaryText)
                }
                .padding(.vertical, 15)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 20).fill(.white.opacity(0.3)))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white, lineWidth: 1))
            }
            .padding(.horizontal)
        }
    }
}
