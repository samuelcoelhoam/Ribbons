//
//  InterestView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/09/25.
//


import SwiftUI
import CloudKit

struct InterestView: View {
    let user: User
    @EnvironmentObject var userRepository: UserRepository
    
    @State private var interests: [InterestItem] = [InterestItem(owner: nil, recordID: CKRecord.ID(), id: "", displayName: "Cult of The Lamb", details: ["Roguelike"], imageURL: "https://upload.wikimedia.org/wikipedia/en/d/d4/Cult_of_the_Lamb_Key_Art.png", service: .steam, category: .game, date: Date.now)]
    @State private var isLoading = true
    @State private var selectedCategory: MediaCategory? = nil
    
    var filteredInterests: [InterestItem] {
        if let selectedCategory {
            return interests.filter { $0.category == selectedCategory }
        } else {
            return interests
        }
    }
    
    var body: some View {
        VStack(alignment: .center, spacing: 16) {
            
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
            
            if isLoading {
                VStack {
                    Text("Loading interests...")
                        .font(.archivo(14, weight: .regular))
                        .foregroundStyle(.secondaryText)
                    ProgressView()
                        .padding(.top, 4)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if interests.isEmpty {
                VStack(alignment: .center) {
                    Text("\(user.name ?? "This user") hasn’t added any interests yet")
                        .font(.archivo(14, weight: .regular))
                        .foregroundStyle(.terciaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                        .padding(.vertical)
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredInterests, id: \.id) { item in
                            MediaCard(item: item)
                                .padding(.horizontal)
                        }
                    }
                }
            }
        }
        .onAppear {
            loadInterests()
        }
    }
    
    private func loadInterests() {
        isLoading = true
        userRepository.fetchFriendInterest(of: user) { items in
            DispatchQueue.main.async {
                self.interests = items
                self.isLoading = false
            }
        }
    }
}

#Preview {
    InterestView(user: User(userId: CKRecord.ID().recordName, email: "", name: "Sabrina", profilePic: UIImage(named: "music-ShortNSweet"), interests: []))
        .environmentObject(UserRepository.shared)
}
