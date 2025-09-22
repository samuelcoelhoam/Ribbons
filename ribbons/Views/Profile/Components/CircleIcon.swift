//
//  CircleIcon.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 16/09/25.
//

import SwiftUI

struct CircleIcon: View {
    let systemName: String
    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 20, weight: .bold))
            .foregroundStyle(.primaryText)
            .frame(width: 36, height: 36)
            .background(Circle().fill(.thickMaterial))
    }
}
