//
//  ConnectButton.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 26/08/25.
//

import SwiftUI

struct ConnectButton: View {
    let platform: String
    let size: CGFloat
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .foregroundStyle(.ourWhite.opacity(0.7))
                .frame(maxWidth: .infinity, maxHeight: 50)
            
            HStack (spacing: 15) {
                Image(platform)
                    .resizable()
                    .frame(width: platform.lowercased() == "hardcover" ? size/2 + size/4 : size, height: platform.lowercased() == "youtube" ? size/2 + size/4 : size)
                    .padding(.vertical, 8)
                    .background {
                        if platform.lowercased() == "spotify" {
                            RoundedRectangle(cornerRadius: 10)
                                .frame(width: 32, height: 32)
                                .foregroundStyle(Color.black)
                        }
                    }
                
                Text("Connect")
                    .font(.archivo(16, weight: .bold))
                    .foregroundStyle(.primaryText)
            }
        }
    }
}
 
