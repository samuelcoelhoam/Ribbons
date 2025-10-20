//
//  UserCapsule.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 14/10/25.
//

import SwiftUI

struct UserCapsule: View {
    @State var item: MediaItem
    
    var body: some View {
        HStack {
            if let profilePic = item.owner?.profilePic {
                Image(uiImage: profilePic)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 25, height: 25)
                    .clipShape(Circle())
            } else {
                Image(systemName: "person.circle.fill")
                    .foregroundStyle(.accent)
                    .frame(width: 25, height: 25)
                    .clipShape(Circle())
            }
            
            if let name = item.owner?.name {
                Text(name)
                    .font(.archivo(16, weight: .bold))
                    .foregroundStyle(.primaryText)
            } else {
                Text("...")
                    .font(.archivo(16, weight: .bold))
                    .foregroundStyle(.primaryText)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 5)
        .background(
            Capsule()
                .fill(.ourWhite.opacity(0.3))
        )
        .overlay(
            Capsule()
                .stroke(.ourWhite, lineWidth: 1)
        )
    }
}
