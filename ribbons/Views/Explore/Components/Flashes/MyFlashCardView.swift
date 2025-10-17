//
//  MyFlashCardView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 14/10/25.
//
import SwiftUI

struct MyFlashCardView: View {
    let background = AnyShapeStyle(Color.white.opacity(0.9))
    @EnvironmentObject var userRepository: UserRepository
    
    var body: some View {
        NavigationLink {
            PostFlash()
                .navigationBarBackButtonHidden(true)
        } label: {
            VStack (spacing: 10) {
                
                ZStack(alignment: .bottomTrailing) {
                    if let pic = userRepository.currentUserModel?.profilePic {
                        Image(uiImage: pic)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 66, height: 66)
                            .cornerRadius(18, corners: .allCorners)
                    } else {
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 66, height: 66)
                            .cornerRadius(18, corners: .allCorners)
                    }
                        
                    
                    NavigationLink {
                        PostFlash()
                            .navigationBarBackButtonHidden(true)
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(Color.accentColor)
                            .frame(width: 23, height: 23)
                            .background(Circle().fill(.thickMaterial))
                            .overlay(Circle().stroke(.white.opacity(1), lineWidth: 1))
                    }
                    .offset(x: 4, y: 8)
                }
                
                Text("Your Flash")
                    .font(.archivo(13, weight: .regular))
                    .foregroundStyle(.offBlack)
                    .padding(.horizontal)
                    .accessibilityLabel("Flashes Section")
                    .accessibilityHint("Here you can find your flashes")
            }
        }
    }
}
