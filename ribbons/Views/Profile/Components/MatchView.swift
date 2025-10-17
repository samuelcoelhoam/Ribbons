//
//  MatchView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 16/09/25.
//

import SwiftUI
import CloudKit

struct MatchView: View {
    let user: User
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var matchService: MatchService
    
    var filters: [MediaCategory] = [.album, .artist, .channel, .game, .book, .video]
    
    @State private var matches: [Match] = []
    @State private var isLoading = true
    @State private var selectedCategory: MediaCategory? = nil
    
    //
    var filteredMatches: [Match] {
        if let selectedCategory {
            return matches.filter { match in
                match.interests.contains { $0.category == selectedCategory }
            }
        } else {
            return matches
        }
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 16) {
            
            //
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    Button {
                        selectedCategory = nil
                    } label: {
                        Text("All")
                            .font(.archivo(16, weight: .medium))
                            .foregroundStyle(selectedCategory == nil ? Color.white : Color.gray.opacity(0.9))
                            .padding(.horizontal, 15)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(selectedCategory == nil ? Color.primaryText : Color.gray.opacity(0.1))
                            )
                            .overlay(
                                Capsule().stroke(.offWhite, lineWidth: 1.5)
                            )
                    }
                    
                    ForEach(filters, id: \.self) { category in
                        FilterButton(
                            label: category.label,
                            isSelected: selectedCategory == category
                        ) {
                            selectedCategory = category
                        }
                    }
                }
                .padding(.horizontal)
            }
            
            //
            if isLoading {
                Spacer()
                VStack {
                    Text("Loading matches...")
                        .font(.archivo(14, weight: .regular))
                        .foregroundStyle(.secondaryText)
                    ProgressView()
                        .padding(.top, 4)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                Spacer()
                
            //
            } else if filteredMatches.isEmpty {
                VStack(alignment: .center) {
                    Spacer()
                    if let selectedCategory = selectedCategory {
                        ContentUnavailableView {
                            Label {
                                Text(selectedCategory.emptyTitle)
                                    .font(.archivo(15, weight: .medium))
                                    .foregroundColor(.secondaryText)
                            } icon: {
                                Image(systemName: selectedCategory.emptyIcon)
                                    .foregroundColor(.secondaryText)
                            }
                        } description: {
                            Text(selectedCategory.emptyDescription)
                                .foregroundColor(.secondaryText.opacity(0.8))
                        }
                        .padding()
                    }
                    Spacer()
                }
                
            //
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredMatches) { match in
                            MatchCard(match: match, userRepository: userRepository)
                                .padding(.horizontal)
                        }
                    }
                    .animation(.snappy, value: selectedCategory)
                }
            }
        }
        .onAppear {
            
            if user.userId == userRepository.currentUserModel?.userId {
                matchService.fetchMatchesAsModel { result in
                    switch result {
                    case .success(let records):
                        matches = records
                        isLoading = false
                    case .failure(_):
                        print("error")
                        isLoading = false
                    }
                }
            } else {
                matchService.fetchDualMatchesAsModel(friend: user) { result in
                    switch result {
                    case .success(let records):
                        matches = records
                        isLoading = false
                    case .failure(_):
                        print("error")
                        isLoading = false
                    }
                }
            }
        }
    }
}
