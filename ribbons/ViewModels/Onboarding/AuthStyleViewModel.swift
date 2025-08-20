//
//  AuthStyleViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 16/08/25.
//

import SwiftUI

class AuthStyleViewModel: ObservableObject {
    @Published var showText = false
    @Published var showSign = false
    @Published var paddingBottomText = 112
    
    func startAnimations(items: [FloatingItem]) {
        
        let maxDelay = (items.map { $0.delay }.max() ?? 0) + 0.5
        DispatchQueue.main.asyncAfter(deadline: .now() + maxDelay) {
            withAnimation(.easeIn(duration: 0.6)) {
                self.showText = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                withAnimation(.easeIn(duration: 0.6)) {
                    self.paddingBottomText = 0
                    self.showSign = true
                }
            }
        }
    }
    
    func imageSize(for geo: GeometryProxy, item: FloatingItem) -> CGSize {
        let type = item.type
        let baseWidth = geo.size.width
        let baseHeight = geo.size.height
        
        if type == .book {
            return CGSize(width: baseWidth * (70/300), height: baseHeight * (94/674))
        } else if type == .disco {
            return CGSize(width: baseWidth * (100/300), height: baseWidth * (100/300))
        } else {
            return CGSize(width: baseWidth * (70/300), height: baseWidth * (70/300))
        }
    }
}
