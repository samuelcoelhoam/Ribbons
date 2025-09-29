//
//  CommentView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 29/09/25.
//

import SwiftUI


struct ExpandedCommentCapsule<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        HStack {
            content
                .font(.archivo(16, weight: .regular))
                .foregroundStyle(.secondaryText.opacity(1.5))
                .lineLimit(4)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .multilineTextAlignment(.center)
        }
        .frame(minHeight: 40)
        .frame(maxWidth: .infinity, alignment: .center)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.primaryText.opacity(0.4))
        )
    }
}

struct CommentCapsule<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        HStack {
            content
                .font(.archivo(16, weight: .regular))
                .foregroundStyle(.secondaryText.opacity(1.5))
                .lineLimit(1)
                .truncationMode(.tail)
                .padding(.horizontal, 20)
        }
        .frame(height: 40)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Capsule()
                .fill(Color.primaryText.opacity(0.4))
        )
    }
}

struct CommentView: View {
    let comment: String
    
    var body: some View {
        CommentCapsule {
            Text(comment)
        }
    }
}

struct ExpandedCommentView: View {
    let comment: String
    
    var body: some View {
        ExpandedCommentCapsule {
            Text(comment)
        }
    }
}
