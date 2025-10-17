//
//  FlashSectionView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 14/10/25.
//

import SwiftUI

struct FlashSectionView: View {
    @EnvironmentObject var userRepository: UserRepository

    var body: some View {
        HStack {
            MyFlashCardView()
                .padding(.leading, 5)
        }
        
    }
}

#Preview {
    FlashSectionView()
}
