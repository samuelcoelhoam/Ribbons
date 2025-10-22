//
//  FlashSectionView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 14/10/25.
//

import SwiftUI

struct FlashSectionView: View {
    @EnvironmentObject var userRepository: UserRepository
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @StateObject private var flashFeedViewModel = FlashFeedViewModel(userRepository: UserRepository.shared)
    @State private var showingViewer = false
    @State private var navigateToPostFlash = false
    
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                // Card do usuário atual
                MyFlashCardView(onImageTapped: handleMyFlashTapped)
                    .environmentObject(flashFeedViewModel)
                    .padding(.leading, 5)
                    .padding(.trailing, -6)
                
                // Cards dos amigos
                ForEach(friendFlashUsers, id: \.user.recordID) { userFlashes in
                    FriendFlashCardView(userFlashes: userFlashes) {
                        handleFriendFlashTapped(userFlashes)
                    }
                    .environmentObject(flashFeedViewModel)
                }
            }
            .padding(.trailing, 5)
        }
        .sheet(isPresented: $showingViewer) {
            FlashViewer(viewModel: flashFeedViewModel)
                .presentationDetents([.large])
                .presentationDragIndicator(.hidden)
                .presentationCornerRadius(0)
                .background(Color.black.ignoresSafeArea())
        }

        .background(
            NavigationLink(destination: PostFlash().environmentObject(flashFeedViewModel), isActive: $navigateToPostFlash) {
                EmptyView()
            }
                .hidden()
        )
        .onAppear {
            flashFeedViewModel.loadFlashesFeed()
        }
    }
    
    // MARK: - Computed
    private var friendFlashUsers: [UserFlashes] {
        guard let currentUser = userRepository.currentUser else { return [] }
        return flashFeedViewModel.flashesByUser.filter {
            $0.user.recordID != currentUser.recordID
        }
    }
    
    // MARK: - Ação ao tocar na imagem do FlashCard
    private func handleMyFlashTapped() {
        guard let currentUser = userRepository.currentUser else {
            navigateToPostFlash = true
            return
        }
        
        // Verifica se há algum flash do usuário atual
        if let userFlashes = flashFeedViewModel.flashesByUser.first(where: { $0.user.recordID == currentUser.recordID }),
           !userFlashes.flashes.isEmpty {
            
            // Move o viewer para o índice desse usuário
            if let userIndex = flashFeedViewModel.flashesByUser.firstIndex(where: { $0.user.recordID == currentUser.recordID }) {
                flashFeedViewModel.currentUserIndex = userIndex
                flashFeedViewModel.currentFlashIndex = 0
                showingViewer = true
            }
            
        } else {
            // Nenhum flash: vai para PostFlash()
            navigateToPostFlash = true
        }
    }
    
    private func handleFriendFlashTapped(_ userFlashes: UserFlashes) {
        if let index = flashFeedViewModel.flashesByUser.firstIndex(where: { $0.user.recordID == userFlashes.user.recordID }) {
            flashFeedViewModel.currentUserIndex = index
            flashFeedViewModel.currentFlashIndex = 0
            showingViewer = true
        }
    }
}
