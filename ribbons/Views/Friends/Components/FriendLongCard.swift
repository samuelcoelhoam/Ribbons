//
//  FriendLongCard.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 02/09/25.
//

import SwiftUI

struct FriendLongCard: View {
    
    let friend: User
    
    var body: some View {
        NavigationLink {
            ProfileView(user: friend, profileViewModel: ProfileViewModel())
        } label: {
            HStack {
                if let image = friend.profilePic {
                    Image(uiImage: image)
                        .resizable()
                        .frame(width: 40, height: 40)
                        .clipShape(Circle())
                } else {
                    Circle().fill(.gray).frame(width: 40, height: 40)
                }
                
                Text(friend.name ?? "Sem nome")
            }
        }
    }
}
