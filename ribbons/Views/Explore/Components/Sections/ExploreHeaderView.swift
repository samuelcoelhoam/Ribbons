//
//  ExploreHeaderView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/09/25.
//

import SwiftUI
import CloudKit

struct ExploreHeaderView: View {
    
    let user = User(
        userId: CKRecord.ID().recordName,
        email: "test@example.com",
        name: "Sabrina",
        profilePic: UIImage(named: "music-ShortNSweet"),
        interests: []
    )
    
    @EnvironmentObject var userRepository: UserRepository

    var body: some View {
        var interest = InterestItem(
            owner: user,
            recordID: CKRecord.ID(),
            id: "",
            displayName: "My Chemical Romance",
            details: ["Emo"],
            imageURL: "https://www.emp-online.com/dw/image/v2/BBQV_PRD/on/demandware.static/-/Sites-master-emp/default/dw46b9c038/images/4/2/9/9/429990.jpg?sfrm=png",
            service: .appleMusic,
            category: .album,
            date: Date.now
        )
        
        HStack {
            Spacer()

            NavigationLink {
                NotificationsView()
            } label: {
                CircleIcon(image: Image(systemName: "bell.fill"))
                    .foregroundStyle(.accent)
            }
            .accessibilityLabel("Notifications Button")
            .accessibilityHint("Touch to see your notifications")
            
            NavigationLink {
                MediaCardExpanded(item: interest)
            } label: {
                CircleIcon(image: Image(systemName: "heart.fill"))
                    .foregroundStyle(.accent)
            }
            .accessibilityLabel("Notifications Button")
            .accessibilityHint("Touch to see your notifications")

            if let user = userRepository.currentUserModel {
                NavigationLink {
                    ProfileView(user: user, profileViewModel: ProfileViewModel())
                } label: {
                    if let pic = user.profilePic {
                        Image(uiImage: pic)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 36, height: 36)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(.thickMaterial, lineWidth: 1))
                    } else {
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .scaledToFill()
                            .font(.system(size: 20))
                            .foregroundStyle(.secondaryText)
                            .frame(width: 36, height: 36)
                            .background(Circle().fill(.thickMaterial))
                    }
                }
                .accessibilityLabel("Profile")
                .accessibilityHint("Touch to see your profile")
            }
        }
        .padding()
    }
}
