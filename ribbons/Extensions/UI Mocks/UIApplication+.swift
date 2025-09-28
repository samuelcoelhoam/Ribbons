//
//  UIApplication+.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 26/09/25.
//

import Foundation
import UIKit

extension UIApplication {
    func endEditing() {
        sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
