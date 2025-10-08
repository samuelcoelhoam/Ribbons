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
    var onSelect: ((MediaItem) -> Void)? = nil
    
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
            VStack(spacing: 0) {
                HeaderMediaView(item: item)
                    .padding(.horizontal, 15)
                    .padding(.top, 10)
                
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
            
            NoteView(item: item)
            .padding(.top, 30)
            .padding(.leading, 15)
        }

    }
}
