//
//  PlayCountView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 15/10/25.
//

import SwiftUI

struct PlayCountView: View {
    var item: MediaItem
    
    var fontSize: CGFloat = 14
    var fontWeight: Font.ArchivoWeight = .regular
    var spacing: CGFloat = 6
    var padding: EdgeInsets = .init()
    var iconColor: Color = .primaryText
    var textColor: Color = .primaryText
    
    var body: some View {
        HStack(spacing: spacing) {
            Image(systemName: "triangle.fill")
                .rotationEffect(.degrees(90))
                .font(.archivo(fontSize, weight: fontWeight))
                .foregroundStyle(iconColor)
                .accessibilityHidden(true)
            
            Text("\(item.playCount ?? 0) plays this week")
                .font(.archivo(fontSize, weight: fontWeight))
                .foregroundStyle(textColor)
            
            if let service = item.service {
                Image(service.iconName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 18, height: 18)
                    .onTapGesture {
                        if let link = item.link,
                           let url = URL(string: link) {
                            UIApplication.shared.open(url)
                        }
                    }
                    .accessibilityLabel("\(service.displayName) icon")
                    .accessibilityHint("Touch to go.")
            }
        }
        .padding(padding)
    }
}
