//
//  ToastModel.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 04/09/25.
//

import Foundation
import SwiftUICore
import SwiftUI

struct Toast: Equatable {
  var style: ToastStyle
  var message: String
  var duration: Double = 3
  var width: Double = .infinity
}


enum ToastStyle {
  case error
  case warning
  case success
  case info
}

extension ToastStyle {
  var themeColor: Color {
    switch self {
    case .error: return Color.red
    case .warning: return Color.orange
    case .info: return Color.blue
    case .success: return Color.accentColor
    }
  }
  
  var iconFileName: String {
    switch self {
    case .info: return "info.circle.fill"
    case .warning: return "exclamationmark.triangle.fill"
    case .success: return "checkmark.circle.fill"
    case .error: return "xmark.circle.fill"
    }
  }
}

extension ToastStyle {
    var feedbackType: SensoryFeedback {
        switch self {
        case .success:
            .success
        case .error:
            .error
        case .warning:
            .warning
        case .info:
            .warning
        }
    }
}
