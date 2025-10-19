//
//  ExploreFeedView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/09/25.
//

import SwiftUI

struct FeedSection: View {
    var openExpanded = false
    @Binding var selectedCategory: MediaCategory?
    var services: [Service]
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject private var chatListViewModel: ChatListViewModel
    @State private var targetChat: Chat?
    @State private var chatInterest: MediaItem? = nil
    let chatService = ChatService.shared
    @State private var navigateToChat = false

    @State private var targetChat: Chat?
    @State private var chatInterest: MediaItem? = nil
    let chatService = ChatService.shared
    @State private var navigateToChat = false

    @State var showExpanded = false
    @State var selectedItem: MediaItem? = nil
    
    @State var navigateToShare = false
    @State var shareInterest: MediaItem? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                if !exploreViewModel.allMedia.isEmpty {
                    if let category = selectedCategory {
                        FilterView(category: category, showExpanded: $showExpanded, selectedItem: $selectedItem)
                    } else {
                        FeedView(showExpanded: $showExpanded, selectedItem: $selectedItem)
                    }
                } else {
                    EmptyFeedView(services: services)
                }
            }
        }
        .sheet(isPresented: .init(
            get: { selectedItem != nil },
            set: { if !$0 { selectedItem = nil } }
        )) {
            if let item = selectedItem {
                OpenMediaCard(item: item, selectedItem: $selectedItem, interestToShare: $shareInterest, navigateToShare: $navigateToShare, onReply: {
                    handleReply(for: selectedItem!)
                })
                    .environmentObject(userRepository)
                    .environmentObject(exploreViewModel)
            } else {
                EmptyView()
            }
        }
        .navigationDestination(isPresented: $navigateToShare) {
            if let shareInterest = shareInterest {
                ShareInterestView(interest: shareInterest)
                    .environmentObject(userRepository)
            }
        }
        .navigationDestination(isPresented: $navigateToChat) {
            if let chat = targetChat, let match = chatInterest {
                ChatView(chat: chat, item: match)
                    .environmentObject(ChatService.shared)
                    .environmentObject(exploreViewModel)
            } else {
                EmptyView()
            }
        }
    }
    
    private func handleReply(for item: MediaItem) {
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedItem = nil
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            
            targetChat = chatService.chats.first(where: { $0.userIds.contains(item.owner?.userId ?? " ") })
                chatInterest = item
                navigateToChat = true
            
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
                        .background(RoundedRectangle(cornerRadius: 25).fill(.ourWhite.opacity(0.3)))
                        .overlay(RoundedRectangle(cornerRadius: 25).stroke(.ourWhite, lineWidth: 1))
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
