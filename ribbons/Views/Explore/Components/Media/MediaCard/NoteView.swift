//
//  NoteView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 08/10/25.
//

import SwiftUI

struct NoteView: View {
    @Binding var item: MediaItem
    @EnvironmentObject var userRepository: UserRepository
    
    @State private var float = false
    @State private var editingComment = false
    @State private var newComment: String = ""
    @State private var offset = CGSize.zero
    @FocusState private var isTextFieldFocused: Bool
    @State private var animationPhase: CGFloat = 0
    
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
                .focused($isTextFieldFocused)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                        isTextFieldFocused = true
                    }
                }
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
                                .fill(.primaryText.opacity(0.4))
                        )
                        .overlay(
                            Capsule()
                                .stroke(.white, lineWidth: 1)
                        )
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
                        .onTapGesture {
                            newComment = ""
                            editingComment = true
                        }
                }
            }
        }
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
