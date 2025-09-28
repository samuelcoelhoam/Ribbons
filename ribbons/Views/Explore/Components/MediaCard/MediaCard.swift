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
    var item: MediaItem
    var onDelete: ((InterestItem) -> Void)? = nil
    
    @EnvironmentObject var userRepository: UserRepository
    @State private var shouldShowDelete = false
    @State private var interestToDelete: InterestItem? = nil
    
    private var detailText: String {
        item.details?.compactMap { $0 }.joined(separator: ", ") ?? ""
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // MARK: - Header
            HeaderMediaView(item: item)
                .padding(.horizontal, 15)
                .padding(.top, 10)
            
            // MARK: - Main Content
            MainContentMediaView(item: item, detailText: detailText)
                .padding(.horizontal)
                .padding(.vertical, 12)
        }
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.white.opacity(0.3))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(.white, lineWidth: 1)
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
