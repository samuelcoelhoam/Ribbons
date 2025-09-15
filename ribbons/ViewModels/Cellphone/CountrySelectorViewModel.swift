//
//  CountrySelectorViewModel.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 02/09/25.
//
import Foundation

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
                self.countries = decoded.sorted {
                    $0.localizedName.localizedCaseInsensitiveCompare($1.localizedName) == .orderedAscending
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
