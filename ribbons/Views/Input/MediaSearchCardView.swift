//
//  MediaSearchCardView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 21/09/25.
//

import SwiftUI
import CloudKit

struct MediaSearchCardView: View {
    let item: MediaItem
    let onTap: () -> Void
    @State private var wasTapped: Bool = false
    @State private var animateCheck = false
    
    @State private var toast: Toast?
    
    var body: some View {
        HStack {
            GeometryReader { geometry in
                CoverView(size: 120, item: item)
                    .position(x: geometry.frame(in: .local).midX, y: geometry.frame(in: .local).midY)
                    .scaleEffect(geometry.size.height / 210)
                
            }
            .shadow(color:.secondaryText.opacity(0.3) , radius: 5)
            .frame(width: 0, height: 120)
            .padding(.trailing, 40)
            .padding(.leading, 20)
            
            
            VStack(alignment: .leading, spacing: 10) {
                Text(item.displayName ?? "Unknown")
                    .font(.archivo(16, weight: .medium))
                    .lineLimit(2)
                if let details = item.details {
                    Text(details.joined(separator: ", "))
                        .font(.archivo(12, weight: .regular))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }
            
            Spacer()
            
            Button {
                if !wasTapped {
                    onTap()
                    
                    withAnimation(.spring()) {
                        wasTapped = true
                    }
                    
                    withAnimation(.spring().delay(0.1)) {
                        animateCheck = true
                    }
                }
            } label: {
                CircleIcon(
                    image: Image(systemName: wasTapped ? "" : "plus"),
                    background: wasTapped ? Color.primaryText : .thickMaterial
                )
                .foregroundStyle(wasTapped ? Color.white : .primaryText)
                .overlay {
                    if wasTapped {
                        Image(systemName: "checkmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .rotationEffect(.degrees(animateCheck ? 360 : 0))
                            .scaleEffect(animateCheck ? 1.0 : 0.8)
                    }
                }
            }
            .sensoryFeedback(.success, trigger: wasTapped)
        }
        .padding(.horizontal, 40)
        .modifier(ToastModifier(toast: $toast))
    }
    
}
