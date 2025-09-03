//
//  Country.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 02/09/25.
//


struct Country: Codable, Identifiable {
    var id = UUID()
    let name_pt: String
    let name_en: String
    let dial_code: String
    let flag: String
    
    var localizedName: String {
        if let languageCode = Locale.preferredLanguages.first?.prefix(2) {
            return languageCode == "pt" ? name_pt : name_en
        }
        return name_en
        
    }
    enum CodingKeys: String, CodingKey {
        case name_pt
        case name_en
        case dial_code
        case flag
        // NÃO incluímos 'id' aqui
    }
}
