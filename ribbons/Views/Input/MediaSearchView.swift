//
//  MediaSearchView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 18/09/25.
//

import SwiftUI
import CloudKit

struct MediaSearchView: View {
    @StateObject private var searchViewModel = MediaSearchViewModel()
    @State var toast: Toast? = nil
    @State var showAlert = false
    var medias : [MediaCategory] = [.book, .artist, .album, .game]

    var body: some View {
        VStack {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                
                TextField("Search music, shows, books, games...", text: $searchViewModel.query)
                    .font(.archivo(16, weight: .medium))
                    .foregroundStyle(.terciaryText)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .foregroundStyle(.white)
                    .shadow(color:.secondaryText.opacity(0.4) ,radius: 2)
            )
            .frame(maxWidth: UIScreen.main.bounds.width * 0.9)
                
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(medias, id: \.self) { category in
                        FilterButton(
                            category: category,
                            isSelected: searchViewModel.category == category
                        ) {
                            searchViewModel.category = category
                        }
                    }
                }
                .padding(.horizontal)
            }
            .padding(.top, 10)
            .padding(.bottom, 5)
            
            HStack {
                Text("\(searchViewModel.category.attribuition)")
                    .font(.archivo(10, weight: .regular))
                    .foregroundStyle(.terciaryText)
                    .padding(.leading, 20)
                
                Spacer()
                
            }
            
            if searchViewModel.isLoading {
                Spacer()
                ProgressView()
                Spacer()
            } else if let error = searchViewModel.errorMessage {
                Spacer()
                Text("Erro: \(error)")
                    .font(.archivo(12, weight: .bold))
                    .foregroundColor(.red)
                Spacer()
            } else {
                if searchViewModel.results.isEmpty {
                    VStack {
                        Spacer()
                        Text("Start searching for \(searchViewModel.category.rawValue)s")
                            .foregroundStyle(.terciaryText)
                            .font(.archivo(16, weight: .regular))
                        Spacer()
                    }
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            ForEach(searchViewModel.results, id: \.id) { item in
                                MediaSearchCardView(item: item) {
                                    searchViewModel.save(media: item) { success in
                                        if success {
                                            toast = Toast(style: .success, message: "\(item.displayName ?? "It") was added to your catalogue!")
                                        } else {
                                            toast = Toast(style: .error, message: "There was an error while saving this media!")
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        .padding(.top, 50)
        .modifier(ToastModifier(toast: $toast))
        .alert("You need to authorize Apple Music.", isPresented: Binding<Bool>(
            get: { searchViewModel.errorMessage != nil },
            set: { if !$0 { searchViewModel.errorMessage = nil } }
        ), actions: {
            Button("Settings") {
                if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(settingsURL)
                }
            }
            Button("Cancel", role: .cancel) {}
        }, message: {
            Text("For search and manual input, it is necessary to allow access to Apple Music – it will not connect to your music history, it is search purpose only.")
        })
    }
    
}

