//
//  RootTabView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 22/09/25.
//

import SwiftUI

enum Tab {
    case explore
    case chat
}

struct RootTabView: View {
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @EnvironmentObject var interestService: InterestService
    let chatService = ChatService.shared
    @StateObject private var chatViewModel = ChatListViewModel()
//    @StateObject private var chatListViewModel = ChatListViewModel()
    @EnvironmentObject private var chatListViewModel: ChatListViewModel
    @EnvironmentObject var backgroundService: BackgroundSyncService
    @State private var didLoadFeed = false
    @State private var selectedTab: Tab = .explore
    @StateObject private var uiState = UIState()
    @State var selectedSection: String = "Explore"

    var body: some View {
        NavigationStack {
                
                ZStack(alignment: .bottom) {
                    Group {
                        switch selectedSection {
                        case "Explore":
                            ExploreView()
                                .environmentObject(userRepository)
                                .environmentObject(exploreViewModel)
                                .environmentObject(interestService)
                                .environmentObject(backgroundService)
                                .environmentObject(chatViewModel)
                                .environmentObject(chatListViewModel)
                            
                        case "Chat":
                            ChatListView()
                                .environmentObject(exploreViewModel)
                                .environmentObject(chatViewModel)
                                .environmentObject(uiState)
                                .environmentObject(chatListViewModel)
                                .navigationBarBackButtonHidden()
                        default:
                            ZStack {
                                
                            }
                        }
                    }
                    
                    if !chatListViewModel.isSearching {
                        RootTab(selectedSection: $selectedSection, sections: ["Explore", "Chat"])
                        .onAppear {
                            Task {
                                await chatService.loadChats()
                                
                                if !didLoadFeed {
                                    exploreViewModel.loadFeed()
                                    exploreViewModel.loadFlashesFeed()
                                    didLoadFeed = true
                                }
                            }
                        }
                    }
                }
                
            }
        
    }
}

import SwiftUI

class UIState: ObservableObject {
    @Published var isSearching: Bool = false
}
