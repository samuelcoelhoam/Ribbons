//
//  View+ToastModifier.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 04/09/25.
//

import Foundation
import SwiftUICore

extension View {

  func toastView(toast: Binding<Toast?>) -> some View {
    self.modifier(ToastModifier(toast: toast))
  }
}
