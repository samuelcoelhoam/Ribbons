//
//  AuthStyleViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 16/08/25.
//

import SwiftUI

class AuthStyleViewModel: ObservableObject {
    @Published var visibleItemIDs: Set<UUID> = []
    @Published var showText = false
    @Published var showSign = false
    
    func startAnimations(items: [FloatingItem]) {
        for item in items {
            DispatchQueue.main.asyncAfter(deadline: .now() + item.delay) {
                self.visibleItemIDs.insert(item.id)
            }
        }
        
        let maxDelay = (items.map { $0.delay }.max() ?? 0) + 0.5
        DispatchQueue.main.asyncAfter(deadline: .now() + maxDelay) {
            withAnimation(.easeIn(duration: 0.6)) {
                self.showText = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                withAnimation(.easeIn(duration: 0.6)) {
                    self.showSign = true
                }
            }
        }
    }
}
