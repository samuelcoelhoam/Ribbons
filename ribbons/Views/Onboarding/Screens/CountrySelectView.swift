//
//  CountrySelectView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 02/09/25.
//

import SwiftUI

struct CountrySelectorView: View {
    @StateObject private var viewModel = CountrySelectorViewModel()
    @State private var searchText = ""
    
    var filteredCountries: [Country] {
        let query = searchText.lowercased()
        let countries = viewModel.countries.sorted { $0.localizedName < $1.localizedName }
        if query.isEmpty {
            return countries
        } else {
            return countries.filter { country in
                country.localizedName.lowercased().contains(query)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // Componente de busca
                TextField("Search country...", text: $searchText)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    .padding(.horizontal)
                
                // Lista de países
                List(filteredCountries, id: \.dial_code) { country in
                    HStack {
                        Text(country.flag)
                        Text(country.localizedName)
                            .font(.body)
                        Spacer()
                        Text(country.dial_code)
                            .foregroundColor(.secondary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        viewModel.selectedCountry = country
                    }
                }
            }
            .navigationTitle("Select Country")
        }
    }
}
