//
//  FooterMediaView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/09/25.
//

import SwiftUI

struct FooterMediaView: View {
    @State var item: MediaItem
    @EnvironmentObject var userRepository: UserRepository
    @State private var editingComment = false
    @State private var newComment: String = ""
    
    var isOwner: Bool {
        guard let currentUser = userRepository.currentUserModel else { return false }
        return item.owner?.recordID == currentUser.recordID
    }
    
    var body: some View {
        HStack {
            if !isOwner {
                    HStack(spacing: 15) {
                        ForEach(["🤩", "👀"], id: \.self) { emoji in
                            Button { print(emoji) } label: {
                                Text(emoji).font(.system(size: 16))
                            }
                            .buttonStyle(.plain)
                        }
                        
                        Button { print("Abrir emojis") } label: {
                            Image(systemName: "plus")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 10)
                    .background(
                        Capsule()
                            .foregroundStyle(.lightPinkButton.opacity(0.5))
                    )
                    
                Spacer()
                    .frame(maxWidth: 10)
                    
                    Button {
                        print("abrir chat")
                    } label: {
                        Image(systemName: "message")
                            .foregroundStyle(.white.opacity(0.6))
                            .font(.system(size: 16))
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 15)
                    .background(
                        Capsule()
                            .foregroundStyle(.pinkButton.opacity(0.25))
                    )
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
