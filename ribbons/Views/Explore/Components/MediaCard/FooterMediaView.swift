//
//  FooterMediaView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 22/09/25.
//

import SwiftUI

struct FooterMediaView: View {
    var item: MediaItem
    
    var body: some View {
        HStack {
            HStack(spacing: 15) {
                ForEach(["🤩", "😭", "👀"], id: \.self) { emoji in
                    Button { print(emoji) } label: {
                        Text(emoji).font(.system(size: 22))
                    }
                    .buttonStyle(.plain)
                }
                
                Button { print("Abrir emojis") } label: {
                    Image(systemName: "plus")
                        .foregroundStyle(.secondaryText)
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 10)
            .background(
                Capsule()
                    .foregroundStyle(.accent)
                    .opacity(0.2)
                    .shadow(radius: 2)
            )
            
            Spacer()
            
            // alinhado com o service do Header
            Button {
                print("abrir chat")
            } label: {
                Image(systemName: "message")
                    .foregroundStyle(.white)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 15)
            .background(
                Capsule()
                    .foregroundStyle(.accent.opacity(0.5))
                    .shadow(radius: 2)
            )
        }
    }
}
