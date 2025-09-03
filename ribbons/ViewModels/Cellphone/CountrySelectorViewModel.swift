//
//  CountrySelectorViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 02/09/25.
//


class CountrySelectorViewModel: ObservableObject {
    @Published var countries: [Country] = []
    @Published var selectedCountry: Country?
    
    init() {
        loadCountries()
        preselectDefaultCountry()
    }
    
    private func loadCountries() {
        if let url = Bundle.main.url(forResource: "countries", withExtension: "json") {
            print("Found JSON at: \(url)")
            do {
                let data = try Data(contentsOf: url)
                let decoded = try JSONDecoder().decode([Country].self, from: data)
                self.countries = decoded.sorted { country1, country2 in
                    // Get the user's preferred locale from their language settings
                    let preferredLocale: Locale
                    if let firstPreferredLanguage = Locale.preferredLanguages.first {
                        preferredLocale = Locale(identifier: firstPreferredLanguage)
                    } else {
                        preferredLocale = Locale.current // Fallback to current locale if no preferences are found
                    }

                    // Fold the names to remove diacritics based on the preferred locale
                    let foldedName1 = country1.localizedName.folding(options: .diacriticInsensitive, locale: preferredLocale)
                    let foldedName2 = country2.localizedName.folding(options: .diacriticInsensitive, locale: preferredLocale)

                    // Compare the folded strings
                    return foldedName1.compare(foldedName2, options: .caseInsensitive) == .orderedAscending
                }
            } catch {
                print("Failed to decode JSON: \(error)")
            }
        } else {
            print("countries.json not found in bundle!")
        }
    }
    
    private func preselectDefaultCountry() {
        self.selectedCountry = countries.first(where: { $0.dial_code == "+55" })
    }
}
