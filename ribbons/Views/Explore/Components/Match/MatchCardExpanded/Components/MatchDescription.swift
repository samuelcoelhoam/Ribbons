//
//  MatchDescription.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/10/25.
//

import SwiftUI

struct MatchDescription: View {
    let friendName: String
    
    var body: some View {
        (Text("Between ")
         + Text("**You**")
            .foregroundStyle(.primaryText)
         + Text(" and ")
         + Text("**\(friendName)**")
            .foregroundStyle(.primaryText)
        )
        .font(.archivo(16))
        .foregroundStyle(.secondaryText)
    }
}
