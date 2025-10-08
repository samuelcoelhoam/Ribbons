//
//  NoteView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 08/10/25.
//

import SwiftUI

struct NoteView: View {
    @State var item: MediaItem
    @EnvironmentObject var userRepository: UserRepository
    
    @State private var editingComment = false
    @State private var newComment: String = ""
    @State private var offset = CGSize.zero
    
    var isOwner: Bool {
        guard let currentUser = userRepository.currentUserModel else { return false }
        return item.owner?.recordID == currentUser.recordID
    }
    
    var body: some View {
        ZStack {
            if editingComment {
                TextField("Add a note...", text: $newComment, onCommit: {
                    saveComment(newComment)
                })
                .font(.archivo(14, weight: .regular))
                .foregroundStyle(.terciaryText)
                .padding(.vertical, 8)
                .padding(.horizontal, 10)
                .background(
                    Capsule()
                        .fill(Color.primaryText.opacity(0.2))
                )
                .overlay(
                    Capsule()
                        .stroke(.white, lineWidth: 1)
                )
                .frame(maxWidth: UIScreen.main.bounds.width * 0.7, alignment: .leading)
            } else {
                if let comment = item.comment, !comment.isEmpty {
                    Text(comment)
                        .font(.archivo(14, weight: .regular))
                        .foregroundStyle(.secondaryText)
                        .lineLimit(1)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 10)
                        .background(
                            Capsule()
                                .fill(.primaryText.opacity(0.5))
                        )
                        .overlay(
                            Capsule()
                                .stroke(.white, lineWidth: 1)
                        )
                        .frame(maxWidth: UIScreen.main.bounds.width * 0.7, alignment: .leading)
                        .onTapGesture {
                            newComment = comment
                            editingComment = true
                        }

                } else {
                    Text("Add notes...")
                        .font(.archivo(14, weight: .regular))
                        .foregroundStyle(.secondaryText)
                        .lineLimit(1)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 10)
                        .background(
                            Capsule()
                                .fill(.grayLight.opacity(0.4))
                        )
                        .overlay(
                            Capsule()
                                .stroke(.white, lineWidth: 1)
                        )
                        .frame(maxWidth: UIScreen.main.bounds.width * 0.7, alignment: .leading)
                        .onTapGesture {
                            editingComment = true
                        }
                }
            }
        }
        .offset(offset)
        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: offset)
    }
    
    private func saveComment(_ text: String) {
        userRepository.updateComment(for: item as! InterestItem, newComment: text) { success in
            if success {
                item.comment = text
                editingComment = false
            }
        }
    }
}
