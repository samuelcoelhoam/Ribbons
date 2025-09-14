//
//  YoutubeTrackView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 14/09/25.
//


//
//  SteamTrackView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 14/09/25.
//


import SwiftUI

struct HardCoverTrackView: View {
    let imagens = ["hardcover-DomCasmurro", "hardcover-HarryPotter", "hardcover-Hobbit", "hardcover-Madonna", "hardcover-PrideAndPrejudice", "hardcover-Selecao", "hardcover-TheLittle", "hardcover-WhiteNights"]
    
    @State private var offsetX: CGFloat = 0
    let spacing: CGFloat = 150
    
    var body: some View {
        ZStack {
            ForEach((imagens + imagens).indices, id: \.self) { i in
                Image(imagens[i % imagens.count])
                    .resizable()
                    .scaledToFill()
                    .frame(width: 91, height: 131)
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
