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
            .padding(.vertical, 15)
            
            if searchViewModel.isLoading {
                Spacer()
                ProgressView()
                Spacer()
            } else if let error = searchViewModel.errorMessage {
                Spacer()
                Text("Erro: \(error)")
                    .foregroundColor(.red)
                Spacer()
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        ForEach(searchViewModel.results, id: \.id) { item in
                            SearchMediaView(item: item) {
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
        .padding(.top, 50)
        .modifier(ToastModifier(toast: $toast))
    }
    
}

