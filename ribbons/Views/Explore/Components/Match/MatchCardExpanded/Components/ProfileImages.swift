//
//  ProfileImages.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/10/25.
//

import SwiftUI

struct ProfileImages: View {
    let userProfilePic: UIImage
    let friendProfilePic: UIImage
    
    var body: some View {
        HStack(spacing: -15) {
            ProfileImage(image: userProfilePic, size: 70)
            ProfileImage(image: friendProfilePic, size: 70)
        }
    }
}
