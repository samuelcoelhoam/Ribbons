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
                            
                        case "Chat":
                            ChatListView()
                                .environmentObject(exploreViewModel)
                                .environmentObject(chatViewModel)
                                .environmentObject(uiState)
                                .navigationBarBackButtonHidden()
                        default:
                            ZStack {
                                
                            }
                        }
                    }
                    
                    if !chatViewModel.isSearching {
                        RootTab(selectedSection: $selectedSection, sections: ["Explore", "Chat"])
//                        ZStack {
//                            // Fundo principal
//                            RoundedRectangle(cornerRadius: 30)
//                                .fill(Color.white)
//                                .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 2)
//                            
//                            // Fundo de destaque
//                            HStack {
//                                if selectedTab == .explore {
//                                    RoundedRectangle(cornerRadius: 30)
//                                        .fill(Color.gray.opacity(0.2))
//                                        .padding(.vertical,5)
//                                        .padding(.leading, 5)
//                                        .padding(.trailing, 85)
//                                    Spacer()
//                                } else {
//                                    Spacer()
//                                    RoundedRectangle(cornerRadius: 30)
//                                        .fill(Color.gray.opacity(0.2))
//                                        .padding(.vertical,5)
//                                        .padding(.trailing, 5)
//                                        .padding(.leading, 85)
//                                }
//                            }
//                            .animation(.easeInOut(duration: 0.2), value: selectedTab)
//                            
//                            // Botões
//                            HStack (spacing: 30){
//                                // Explore Button
//                                Button {
//                                    selectedTab = .explore
//                                } label: {
//                                    VStack(spacing: 4) {
//                                        Image("exploreIcon")
//                                            .renderingMode(.template)
//                                            .foregroundColor(selectedTab == .explore ? Color.primaryText : Color.gray)
//                                        Text("Explore")
//                                            .font(.system(size: 14, weight: .semibold))
//                                            .foregroundColor(selectedTab == .explore ? Color.primaryText : Color.gray)
//                                    }
//                                    .padding(.vertical, 10)
//                                    .frame(maxWidth: .infinity)
//                                }
//                                
//                                // Chat Button
//                                Button {
//                                    selectedTab = .chat
//                                } label: {
//                                    VStack(spacing: 4) {
//                                        Image("chatIcon")
//                                            .renderingMode(.template)
//                                            .font(.system(size: 22))
//                                            .foregroundColor(selectedTab == .chat ? Color.primaryText : Color.gray)
//                                        Text("Chat")
//                                            .font(.system(size: 14, weight: .semibold))
//                                            .foregroundColor(selectedTab == .chat ? Color.primaryText : Color.gray)
//                                    }
//                                    .padding(.vertical, 10)
//                                    .frame(maxWidth: .infinity)
//                                }
//                            }
//                            .padding(.horizontal, 20)
//                        }
                        .onAppear {
                            Task {
                                await chatService.loadChats()
                                
                                if !didLoadFeed {
                                    exploreViewModel.loadFeed()
                                    didLoadFeed = true
                                }
                            }
                        }
//                        .padding(.horizontal, 100)
//                        .frame(maxHeight: 62) // só altura máxima, sem fixar largura
                    }
                }
                
            }
        
    }
}

import SwiftUI

class UIState: ObservableObject {
    @Published var isSearching: Bool = false
}
