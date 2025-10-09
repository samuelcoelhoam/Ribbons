//
//  KeyboardResponder.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 08/10/25.
//


import SwiftUI
import Combine

final class KeyboardResponder: ObservableObject {
    @Published var keyboardHeight: CGFloat = 0
    private var cancellables = Set<AnyCancellable>()

    init() {
        let willShow = NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)
        let willHide = NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)

        willShow
            .merge(with: willHide)
            .sink { [weak self] notification in
                guard let self = self else { return }

                if notification.name == UIResponder.keyboardWillShowNotification,
                   let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
                    withAnimation(.easeOut(duration: 0.25)) {
                        self.keyboardHeight = frame.height
                    }
                } else {
                    withAnimation(.easeOut(duration: 0.25)) {
                        self.keyboardHeight = 0
                    }
                }
            }
            .store(in: &cancellables)
    }
}