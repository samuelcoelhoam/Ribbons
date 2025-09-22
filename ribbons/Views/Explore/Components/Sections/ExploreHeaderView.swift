//
//  ExploreHeaderView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/09/25.
//

import SwiftUI

struct ExploreHeaderView: View {
    @Binding var shouldOpenManualInput: Bool
    @EnvironmentObject var userRepository: UserRepository

    var body: some View {
        HStack {
            Button {
                shouldOpenManualInput = true
            } label: {
                CircleIcon(systemName: "plus")
            }
            .padding(.trailing, 20)

            Spacer()

            NavigationLink {
                NotificationsView()
            } label: {
                CircleIcon(systemName: "bell.fill")
            }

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
            }
        }
        .padding()
    }
}
