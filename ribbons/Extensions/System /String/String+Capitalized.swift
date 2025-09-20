//
//  String+Capitalized.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 09/08/25.
//

import Foundation

extension String {
    
    func toTitleCase() -> String {
        return self
            .lowercased()
            .split(separator: " ")
            .map { $0.prefix(1).uppercased() + $0.dropFirst() }
            .joined(separator: " ")
    }
}

extension String {
    func digitsOnly() -> String {
        return self.filter("0123456789".contains)
    }
    
    func normalizePhone() -> String {
        var digits = self.digitsOnly()
        

        if digits.hasPrefix("55") {
            digits = "+\(digits)"
        }

        else if digits.count == 10 || digits.count == 11 {
            digits = "+55" + digits
        } else {
            digits = "+55" + digits
        }
        
        return digits
    }
}
