//
//  TrackView.swift
//  kanban
//
//  Created by Jessica Rodrigues on 26/08/25.
//

import SwiftUI

struct TrackView: View {
    let imagens = ["music-Ariana", "music-Breach", "music-CoisasDaGeracao", "music-HappierThanEver", "music-Oceano", "music-RitaLee", "music-ShortNSweet", "music-ThreeCheers"]
    
    @State private var offsetX: CGFloat = 0
    let spacing: CGFloat = 150
    
    var body: some View {
        ZStack {
            ForEach((imagens + imagens).indices, id: \.self) { i in
                DiscoView(name: imagens[i % imagens.count], size: 130)
                    .frame(width: 100, height: 100)
                    .offset(x: offsetFor(i),
                            y: yOffsetFor(i))
            }
        }
        .frame(height: 300)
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

#Preview {
    TrackView()
}
