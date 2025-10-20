//
//  MatchReplyPreviewView 2.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 09/10/25.
//

import SwiftUI

struct InterestReplyPreviewView: View {
    let item: MediaItem
    let isOwner: Bool
    let onCancel: () -> Void
    private var detailText: String {
        item.details?.compactMap { $0 }.joined(separator: ", ") ?? ""
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            // Título lateral + Card
            HStack( spacing: 8) {
                if !isOwner {
                    VStack {
                        Capsule()
                            .fill(Color.accentColor)
                            .frame(width: 4, height: 164)
                    }
                }
                ZStack (alignment: .topLeading){
                    
                    VStack (alignment: isOwner ? .trailing : .leading) {
                        
                        HStack {
                            Text("Interest")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.accent)
                                .padding(.leading, 4)
                            
                        }
                        VStack(spacing: 0) {
                            
                            HeaderReplyMediaView(item: item)
                                .frame(width: UIScreen.main.bounds.width * 230/390)
                                .padding(.top, 4)
                            SecondaryContentMediaView(item: item, detailText: detailText)
                                .frame(width: UIScreen.main.bounds.width * 230/390)
                                .padding(.horizontal, 4)
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.ourWhite.opacity(0.3))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(.ourWhite, lineWidth: 1)
                        )
                    }
                }
                if isOwner {
                    VStack {
                        Capsule()
                            .fill(Color.accentColor)
                            .frame(width: 4, height: 164)
                    }
                }
            }
            
        }
    }
}
