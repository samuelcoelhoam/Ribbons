//
//  SteamTrackView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 26/08/25.
//

import SwiftUI

struct SteamTrackView: View {
    let imagens = ["steam-CultOf", "steam-DeadByDaylight", "steam-Fortnite", "steam-Hollow", "steam-NightInTheWoods", "steam-Omori", "steam-StardewValley", "steam-TheSims4"]
    
    @State private var offsetX: CGFloat = 0
    let spacing: CGFloat = 150
    
    var body: some View {
        ZStack {
            ForEach((imagens + imagens).indices, id: \.self) { i in
                Image(imagens[i % imagens.count])
                    .resizable()
                    .scaledToFill()
                    .frame(width: 110, height: 110)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .offset(x: offsetFor(i),
                            y: yOffsetFor(i))
            }
        }
        .frame(width: .infinity, height: 300)
        .onAppear {
            withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
                offsetX = -CGFloat(imagens.count) * spacing
            }
        }
    }
    
    private func offsetFor(_ index: Int) -> CGFloat {
        return CGFloat(index) * spacing + offsetX
    }
    
    private func yOffsetFor(_ index: Int) -> CGFloat {
        let values: [CGFloat] = [-100, 20]
        return values[index % values.count]
    }
}
