//
//  CountrySelectView.swift
//  ribbons
//
//  Created by Jorge Samuel Silva Coelho on 02/09/25.
//

import SwiftUI

struct CountrySelectorView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var viewModel: CountrySelectorViewModel
    @State private var searchText = ""
    
    var filteredCountries: [Country] {
        let query = searchText.lowercased()
        let countries = viewModel.countries.sorted { $0.localizedName < $1.localizedName }
        if query.isEmpty {
            return countries
        } else {
            return countries.filter { $0.localizedName.lowercased().contains(query) }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                TextField("Search country...", text: $searchText)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    .padding(.horizontal)
                
                List(filteredCountries, id: \.dial_code) { country in
                    HStack {
                        Text(country.flag)
                        Text(country.localizedName)
                            .font(.body)
                            .foregroundStyle(.secondaryText)
                        Spacer()
                        Text(country.dial_code)
                            .foregroundStyle(.secondaryText)
                    }
                    
                    .contentShape(Rectangle())
                    .onTapGesture {
                        viewModel.selectedCountry = country
                        dismiss() 
                    }
                    .listRowBackground(Color.clear)
                }
                .scrollContentBackground(.hidden)
            }
            .background {
                Image(.backgroundStandard)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }
        }
        .navigationBarBackButtonHidden(true)

    }
}
