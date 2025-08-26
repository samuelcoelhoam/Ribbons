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
                .foregroundStyle(.white.opacity(0.7))
                .frame(width: 152, height: 50)
            
            HStack {
                Image(platform)
                    .resizable()
                    .frame(width: size, height: size)
                    .background {
                        if platform.lowercased() == "spotify" {
                            RoundedRectangle(cornerRadius: 10)
                                .frame(width: 30, height: 30)
                                .foregroundStyle(Color.black)
                        }
                    }
                    .padding()
                
                Text("Connect")
                    .font(.archivo(16, weight: .bold))
                    .foregroundStyle(.primaryText)
                    .padding(.trailing, 30)
            }
        }
    }
}
 
