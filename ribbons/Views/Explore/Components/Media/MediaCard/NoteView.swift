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
    
    @State private var editingComment = false
    @State private var newComment: String = ""
    @FocusState private var isTextFieldFocused: Bool
    
    var isOwner: Bool {
        guard let currentUser = userRepository.currentUserModel else { return false }
        return item.owner?.recordID == currentUser.recordID
    }
    
    var body: some View {
        ZStack {
            
            if isOwner {
                
                if editingComment {
                TextField("Add a note...", text: $newComment, onCommit: {
                    saveComment(newComment)
                })
                .font(.archivo(14, weight: .regular))
                .foregroundStyle(.secondaryText)
                .padding(.vertical, 8)
                .padding(.horizontal, 10)
                .background(
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay(
                            Capsule().fill(Color.primaryText.opacity(0.3))
                        )
                )
                .focused($isTextFieldFocused)
                .transition(.asymmetric(insertion: .move(edge: .bottom).combined(with: .opacity),
                                        removal: .move(edge: .top).combined(with: .opacity)))
                .animation(.spring(response: 0.4, dampingFraction: 0.7), value: editingComment)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                        isTextFieldFocused = true
                    }
                }
            } else {
                let hasComment = !(item.comment?.isEmpty ?? true)
                let commentText = hasComment ? item.comment! : NSLocalizedString("note_add", comment: "Add notes")
                
                Text(commentText)
                    .font(.archivo(14, weight: .regular))
                    .foregroundStyle(.secondaryText)
                    .lineLimit(1)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 10)
                    .background(
                        Capsule()
                            .fill(.ultraThinMaterial)
                            .overlay(
                                Capsule().fill(hasComment ? Color.primaryText.opacity(0.3) : Color.secondaryText.opacity(0.3))
                            )
                    )
                    .onTapGesture {
                        withAnimation {
                            newComment = item.comment ?? ""
                            editingComment = true
                        }
                    }
                    .transition(.opacity.combined(with: .scale))
                    .animation(.spring(response: 0.4, dampingFraction: 0.7), value: editingComment)
                }
            } else  {
                
                let hasComment = !(item.comment?.isEmpty ?? true)
                
                if hasComment {
                    
                    Text(item.comment ?? "")
                        .font(.archivo(14, weight: .regular))
                        .foregroundStyle(.secondaryText)
                        .lineLimit(1)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 10)
                        .background(
                            Capsule()
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    Capsule().fill( Color.secondaryText.opacity(0.3))
                                )
                        )
                }
                
            }
        }
    }
    
    private func saveComment(_ text: String) {
        userRepository.updateComment(for: item as! InterestItem, newComment: text) { success in
            if success {
                withAnimation {
                    item.comment = text
                    editingComment = false
                }
            }
        }
    }
}
