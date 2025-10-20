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
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Cover image for \(item.displayName ?? "Unknown")")
            
            VStack(alignment: .leading, spacing: 10) {
                Text(item.displayName ?? "Unknown")
                    .font(.archivo(16, weight: .medium))
                    .lineLimit(2)
                    .accessibilityAddTraits(.isStaticText)
                
                if let details = item.details {
                    Text(details.joined(separator: ", "))
                        .font(.archivo(12, weight: .regular))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                        .accessibilityLabel("Details: \(details.joined(separator: ", "))")
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(createContentAccessibilityLabel())
            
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
                .foregroundStyle(wasTapped ? Color.ourWhite : .primaryText)
                .overlay {
                    if wasTapped {
                        Image(systemName: "checkmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.ourWhite)
                            .rotationEffect(.degrees(animateCheck ? 360 : 0))
                            .scaleEffect(animateCheck ? 1.0 : 0.8)
                    }
                }
            }
            .sensoryFeedback(.success, trigger: wasTapped)
            .accessibilityLabel(wasTapped ? "Added to catalogue" : "Add to catalogue")
            .accessibilityHint(wasTapped ? "Item has been added successfully" : "Double tap to add this item to your catalogue")
            .accessibilityAddTraits(.isButton)
            .accessibilityRemoveTraits(wasTapped ? .isButton : [])
            .accessibilityAddTraits(wasTapped ? .isSelected : [])
        }
        .padding(.horizontal, 40)
        .modifier(ToastModifier(toast: $toast))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Media item: \(item.displayName ?? "Unknown")")
    }
    
    private func createContentAccessibilityLabel() -> String {
        var label = item.displayName ?? "Unknown"
        
        if let details = item.details, !details.isEmpty {
            label += ". Details: \(details.joined(separator: ", "))"
        }
        
        return label
    }
}
