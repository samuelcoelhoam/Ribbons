//
//  HardcoverBookCard.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 10/08/25.
//


import SwiftUI
import HardcoverAPI
import CloudKit

struct MediaCard: View {
    @State var item: MediaItem
    var onDelete: ((InterestItem) -> Void)? = nil
    var onSelect: ((MediaItem) -> Void)? = nil
    @EnvironmentObject var exploreViewModel: ExploreViewModel
    @EnvironmentObject private var chatListViewModel: ChatListViewModel

    @EnvironmentObject var userRepository: UserRepository
    @State private var shouldShowDelete = false
    @State private var interestToDelete: InterestItem? = nil
    
    @State private var editingComment = false
    @State private var newComment: String = ""
    
    private var detailText: String {
        item.details?.compactMap { $0 }.joined(separator: ", ") ?? ""
    }
    
    var isOwner: Bool {
        guard let currentUser = userRepository.currentUserModel else { return false }
        return item.owner?.recordID == currentUser.recordID
    }
    
    var body: some View {
        ZStack(alignment: .topLeading) {
                VStack() {
                    HeaderMediaView(item: item)
                        .padding(.horizontal, 16)
                        .padding(.top, 13)
                        
                        
                    
                    MainContentMediaView(item: item, detailText: detailText)
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                        .padding(.bottom, 22)
                }
            
                
            NoteView(item: $item)
            .padding(.top, 35)
            .padding(.leading, 15)
        }
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ourWhite.opacity(0.3))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(.ourWhite, lineWidth: 2)
        )
        .contextMenu {
            if let interest = item as? InterestItem,
               interest.owner == userRepository.currentUserModel {
                Button(role: .destructive) {
                    interestToDelete = interest
                    shouldShowDelete = true
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            }
        }
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .scale),
            removal: .opacity.combined(with: .slide)
        ))
        .alert("Delete interest?",
               isPresented: $shouldShowDelete,
               presenting: interestToDelete) { interest in
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                userRepository.deleteInterest(interest) { success in
                    if success {
                        print("Deleted \(interest.displayName ?? "")")
                        onDelete?(interest)
                    }
                }
            }
        } message: { interest in
            Text("Are you sure you want to delete \(interest.displayName ?? "this item")?")
        }
    }
}
