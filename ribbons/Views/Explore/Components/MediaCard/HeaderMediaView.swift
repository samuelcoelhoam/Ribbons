//
//  HeaderMediaView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/09/25.
//

import SwiftUI

struct HeaderMediaView: View {
    var item: MediaItem
    
    var body: some View {
        HStack(spacing: 6) {
            NavigationLink {
                ProfileView(user: item.owner, profileViewModel: ProfileViewModel())
            } label: {
                if let profilePic = item.owner?.profilePic {
                    Image(uiImage: profilePic)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 25, height: 25)
                        .clipShape(Circle())
                } else {
                    Image(systemName: "person.circle.fill")
                        .foregroundStyle(.pink)
                        .frame(width: 25, height: 25)
                }
                
                if let ownerName = item.owner?.name {
                    Text("**\(ownerName)** \(item.category.action)")
                        .font(.archivo(14, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            if let service = item.service {
                Image("\(service)")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 25, height: 25)
                    .onTapGesture {
                        if let url = URL(string: service.link) {
                            UIApplication.shared.open(url)
                        }
                    }
            }
        }
    }
}
