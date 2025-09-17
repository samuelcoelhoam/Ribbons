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
    
    @State private var matches: [Match] = []
    @State private var isLoading = true
    @State private var selectedCategory: MediaCategory? = nil
    
    // 🔹 Filtro por categoria usando o primeiro interesse do match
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
            
            // 🔹 Barra de filtros sempre visível
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    Button {
                        selectedCategory = nil
                    } label: {
                        Text("All")
                            .font(.archivo(16, weight: .regular))
                            .foregroundStyle(selectedCategory == nil ? Color.white : Color.gray.opacity(0.9))
                            .padding(.horizontal, 15)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(selectedCategory == nil ? Color.primaryText : Color.gray.opacity(0.1))
                            )
                    }
                    
                    ForEach(MediaCategory.allCases) { category in
                        Button {
                            selectedCategory = category
                        } label: {
                            Text(category.label)
                                .font(.archivo(16, weight: .regular))
                                .foregroundStyle(selectedCategory == category ? Color.white : Color.gray.opacity(0.9))
                                .padding(.horizontal, 15)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule()
                                        .fill(selectedCategory == category ? Color.primaryText : Color.gray.opacity(0.1))
                                )
                        }
                    }
                }
                .padding(.horizontal)
            }
            
            // 🔹 Loading state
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
                
            // 🔹 Empty state
            } else if filteredMatches.isEmpty {
                VStack(alignment: .center) {
                    Text("\(user.name ?? "You") don’t have any matches yet")
                        .font(.archivo(14, weight: .regular))
                        .foregroundStyle(.terciaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                        .padding(.vertical)
                }
                
            // 🔹 Conteúdo
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredMatches) { match in
                            MatchCard(match: match)
                                .padding(.horizontal)
                        }
                    }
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

#Preview {
    // Mock interests
    let mockInterest = InterestItem(
        owner: nil,
        recordID: CKRecord.ID(),
        id: UUID().uuidString,
        displayName: "Cult of the Lamb",
        details: ["Roguelike"],
        imageURL: "https://upload.wikimedia.org/wikipedia/en/d/d4/Cult_of_the_Lamb_Key_Art.png",
        service: .steam,
        category: .game,
        date: Date()
    )
    
    // Mock users
    let user1 = User(
        userId: CKRecord.ID().recordName,
        email: "test@example.com",
        name: "Sabrina",
        profilePic: UIImage(systemName: "person.crop.square.fill"),
        interests: []
    )
    
    let user2 = User(
        userId: CKRecord.ID().recordName,
        email: "friend@example.com",
        name: "Lucas",
        profilePic: UIImage(systemName: "person.circle"),
        interests: []
    )
    
    // Mock match
    let mockMatch = Match(users: [user1, user2], interests: [mockInterest])
    
    // Mock repos/services
    let mockRepo = UserRepository.shared
    let mockService = MatchService.shared
    mockService.matches = [mockMatch]
    
    return MatchView(user: user1)
        .environmentObject(mockRepo)
        .environmentObject(mockService)
}
