//
//  Progress.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 28/09/25.
//

import SwiftUI

struct Progress: View {
    var body: some View {
        ZStack {
            Image(.backgroundLoad)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .primaryText))
                .scaleEffect(1.5)
        }
    }
}

#Preview {
    Progress()
}
