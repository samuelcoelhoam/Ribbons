//
//  BackButton.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 16/09/25.
//

import SwiftUI

struct BackButton: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 20))
                .foregroundStyle(.secondaryText)
                .frame(width: 36, height: 36)
                .background(Circle().fill(.thickMaterial))
        }
    }
}

#Preview {
    BackButton()
}
