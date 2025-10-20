//
//  ShowRateView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/10/25.
//

import SwiftUI

struct ShowRateView: View {
    @Binding var item: MediaItem
    @Binding var editingRating: Bool
    @EnvironmentObject var userRepository: UserRepository
    
    
    var isOwner: Bool {
        guard let currentUser = userRepository.currentUserModel else { return false }
        return item.owner?.recordID == currentUser.recordID
    }
    
    var body: some View {
        
        VStack(alignment: .center, spacing: 20) {
            HStack(alignment: .firstTextBaseline) {
                Spacer()
                
                if isOwner {
                    (Text("You rated ")
                        .font(.archivo(16, weight: .regular))
                        .foregroundStyle(.secondaryText)
                     + Text(item.displayName ?? "")
                        .font(.archivo(16, weight: .bold))
                        .foregroundStyle(.accent)
                    )
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                } else {
                    if let name = item.owner?.name {
                        (Text("\(name) ")
                            .font(.archivo(16, weight: .bold))
                            .foregroundStyle(.accent)
                         + Text("rated")
                            .font(.archivo(16, weight: .regular))
                            .foregroundStyle(.secondaryText)
                        )
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                    }
                }
                
                Spacer()
                
                if isOwner {
                    Button {
                        editingRating = true
                    } label: {
                        Image(.editGray)
                            .font(.system(size: 16,weight: .bold))
                            .frame(width: 16, height: 16)
                            .bold()
                            .foregroundStyle(.terciaryText)
                    }
                }
            }
            HStack {
                let rate = item.rate ?? 0
                ForEach(0..<5, id: \.self) { index in
                    HStack {
                        Text("⭐")
                            .opacity(index < rate ? 1.0: 0.3)
                            .font(.system(size: 32))
                            .padding(2)
                    }
                }
            }
        }
        .padding(15)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ourWhite.opacity(0.3))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(.ourWhite.opacity(0.8), lineWidth: 1)
        )
    }
}
