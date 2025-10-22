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
    @State private var isShowingAuthorizationAlert = false
    var medias: [MediaCategory] = [.book, .artist, .album, .game]

    var body: some View {
        VStack {
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                
                TextField("Search music, shows, books, games...", text: $searchViewModel.query)
                    .font(.archivo(16, weight: .medium))
                    .foregroundStyle(.terciaryText)
                    .accessibilityLabel("Search field")
                    .accessibilityHint("Type to search for music, shows, books, or games")
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .foregroundStyle(.ourWhite)
                    .shadow(color: .secondaryText.opacity(0.4), radius: 2)
            )
            .frame(maxWidth: UIScreen.main.bounds.width * 0.9)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Search bar")
                
            // Category Filters
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(medias, id: \.self) { category in
                        FilterButton(
                            label: category.label,
                            isSelected: searchViewModel.category == category
                        ) {
                            searchViewModel.category = category
                        }
                        .accessibilityLabel("\(category.label) filter")
                        .accessibilityHint("Double tap to filter by \(category.label)")
                        .accessibilityAddTraits(searchViewModel.category == category ? [.isSelected, .isButton] : .isButton)
                    }
                }
                .padding(.horizontal)
            }
            .padding(.top, 10)
            .padding(.bottom, 5)
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Media category filters")
            
            // Attribution
            HStack {
                Text("\(searchViewModel.category.attribuition)")
                    .font(.archivo(10, weight: .regular))
                    .foregroundStyle(.terciaryText)
                    .padding(.leading, 20)
                    .accessibilityLabel("Data provided by \(searchViewModel.category.attribuition)")
                
                Spacer()
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Search attribution information")
            
            // Results Content
            if searchViewModel.isLoading {
                Spacer()
                ProgressView()
                    .accessibilityLabel("Searching for \(searchViewModel.category.rawValue)s")
                Spacer()
            } else if let error = searchViewModel.errorMessage {
                Spacer()
                Text("Error: \(error)")
                    .font(.archivo(12, weight: .bold))
                    .foregroundColor(.red)
                    .accessibilityLabel("Search error: \(error)")
                Spacer()
            } else {
                if searchViewModel.results.isEmpty {
                    VStack {
                        Spacer()
                        Text("Start searching for \(searchViewModel.category.rawValue)s")
                            .foregroundStyle(.terciaryText)
                            .font(.archivo(16, weight: .regular))
                            .accessibilityLabel("No results. Start searching for \(searchViewModel.category.rawValue)s")
                        Spacer()
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Empty search results")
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
                                .accessibilityElement(children: .combine)
                                .accessibilityLabel("\(item.displayName ?? "Unknown item"), \(searchViewModel.category.rawValue)")
                                .accessibilityHint("Double tap to add to your catalogue")
                            }
                        }
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel("Search results for \(searchViewModel.category.rawValue)s")
                }
            }
        }
        .padding(.top, 50)
        .modifier(ToastModifier(toast: $toast))
        .onChange(of: searchViewModel.errorMessage) { _, newValue in
            isShowingAuthorizationAlert = (newValue != nil)
        }
        .alert("You need to authorize Apple Music.", isPresented: $isShowingAuthorizationAlert, actions: {
            Button("Settings") {
                // Clear error safely before/after opening settings
                searchViewModel.errorMessage = nil
                if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(settingsURL)
                }
            }
            .accessibilityLabel("Open settings")
            Button("Cancel", role: .cancel) {
                // Clear error safely on cancel as well
                searchViewModel.errorMessage = nil
            }
            .accessibilityLabel("Cancel and stay in app")
        }, message: {
            Text("For search and manual input, it is necessary to allow access to Apple Music – it will not connect to your music history, it is search purpose only.")
        })
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Media search screen")
    }
}
