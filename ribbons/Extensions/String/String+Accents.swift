//
//  String+Accents.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 02/09/25.
//

import Foundation

extension String {
    var removingAccents: String {
        let locale = Locale(identifier: Locale.preferredLanguages.first ?? "pt-br")
        return self.folding(options: .diacriticInsensitive, locale: locale)
    }
}
