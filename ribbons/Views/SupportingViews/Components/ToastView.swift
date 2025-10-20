//
//  ToastView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 04/09/25.
//

import SwiftUI

struct ToastView: View {
  
  var style: ToastStyle
  var message: String
  var width = CGFloat.infinity
  var onCancelTapped: (() -> Void)
  
  @State private var triggerFeedback = false
  
  var body: some View {
    HStack(alignment: .center, spacing: 12) {
      Image(systemName: style.iconFileName)
        .foregroundColor(style.themeColor)
      Text(message)
        .font(.archivo(14, weight: .medium))
        .foregroundColor(Color.secondaryText)
      
      Spacer(minLength: 10)
      
      Button {
        onCancelTapped()
      } label: {
        Image(systemName: "xmark")
          .foregroundColor(style.themeColor)
      }
    }
    .padding()
    .frame(minWidth: 0, maxWidth: UIScreen.main.bounds.height * 0.8)
    .background(Color.ourWhite)
    .cornerRadius(20)
    .shadow(color: Color.gray.opacity(0.5), radius: 5)
    .padding(.horizontal, 16)
    .padding(.bottom, 40)
    .sensoryFeedback(style.feedbackType, trigger: triggerFeedback)
    .onAppear {
        triggerFeedback.toggle()
    }
  }
}
