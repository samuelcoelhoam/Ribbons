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
    @State private var interests: [InterestItem] = []
    @State private var isLoading = true
    @State private var selectedCategory: MediaCategory? = nil
    
    var filters: [MediaCategory] = [.album, .artist, .channel, .game, .book, .video]
    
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
                                    .fill(selectedCategory == nil ? Color.primaryText : Color.white.opacity(0.1))
                            )
                            .overlay(
                                Capsule().stroke(.offWhite, lineWidth: 1.5)
                            )
                    }
                    
                    ForEach(filters, id: \.self) { category in
                        FilterButton(
                            category: category,
                            isSelected: selectedCategory == category
                        ) {
                            selectedCategory = category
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
                    if !filteredInterests.isEmpty {
                        
                        
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(filteredInterests, id: \.id) { item in
                                    MediaCard(item: item)
                                        .padding(.horizontal)
                                }
                            }
                            .animation(.snappy, value: selectedCategory)
                        }
                        
                    } else {
                        Spacer()
                        Text("\(user.name ?? "This user") hasn’t added any interests of this type yet")
                            .font(.archivo(14, weight: .regular))
                            .foregroundStyle(.terciaryText)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                            .padding(.vertical)
                        Spacer()
                        
                    }
                }
            }
            .onAppear {
                loadInterests()
            }
        }
    
    
    private func loadInterests() {
        isLoading = true
        userRepository.fetchInterest(of: user) { items in
            DispatchQueue.main.async {
                self.interests = items
                self.isLoading = false
            }
        }
    }
}
