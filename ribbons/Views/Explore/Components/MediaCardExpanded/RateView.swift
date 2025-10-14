//
//  RateView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 14/10/25.
//

import SwiftUI

struct RateView: View {
    @State var item: MediaItem
    
    var body: some View {
        ZStack {
            
            if item.rate == nil {
                
                VStack(alignment: .center, spacing: 20) {
                    HStack {
                        Text("You rated ")
                            .font(.archivo(16, weight: .regular))
                            .foregroundStyle(.secondaryText)
                        + Text(item.displayName ?? "")
                            .font(.archivo(16, weight: .bold))
                            .foregroundStyle(.accent)
                        
                        Button {
                            //able to edit
                        } label: {
                            Image(.editGray)
                                .font(.system(size: 16,weight: .bold))
                                .frame(width: 16, height: 16)
                                .bold()
                                .foregroundStyle(.terciaryText)
                            //trocar
                        }
                    }
                    HStack {
                        let rate = item.rate ?? 0
                        ForEach(0..<5, id: \.self) { index in
                            HStack {
                                Text("⭐")
                                    .opacity(index < rate ? 1.0: 0.5)
                                    .font(.system(size: 32))
                            }
                        }
                    }
                }
                .padding(15)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(.white.opacity(0.3))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.white.opacity(0.8), lineWidth: 1)
                )
            }
            
            else {
                Text("Add Rate")
            }
        }
    }
}
