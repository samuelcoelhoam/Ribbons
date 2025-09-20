//
//  MediaSearchView.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 18/09/25.
//

import SwiftUI
import CloudKit

struct MediaSearchView: View {
    @StateObject private var viewModel = MediaSearchViewModel()
    var medias : [MediaCategory] = [.book, .artist, .album, .game]
    
    var body: some View {
        VStack {
            Picker("Category", selection: $viewModel.category) {
                ForEach(medias) { category in
                    Text(category.label).tag(category as MediaCategory)
                }
            }
            .pickerStyle(.segmented)
            .padding()
            
            TextField("Pesquisar \(viewModel.category.label)...", text: $viewModel.query)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)
            
            if viewModel.isLoading {
                ProgressView()
            } else if let error = viewModel.errorMessage {
                Text("Erro: \(error)")
                    .foregroundColor(.red)
            } else {
                List {
                    ForEach(viewModel.results, id: \.id) { item in
                        
                        Button {
                            viewModel.save(media: item)
                        } label: {
                            HStack {
                                if let url = item.imageURL, let imageURL = URL(string: url) {
                                    AsyncImage(url: imageURL) { phase in
                                        switch phase {
                                        case .empty:
                                            ProgressView()
                                        case .success(let image):
                                            image
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 40, height: 60)
                                                .cornerRadius(6)
                                        case .failure:
                                            Color.gray.frame(width: 40, height: 60)
                                        @unknown default:
                                            EmptyView()
                                        }
                                    }
                                }
                                
                                VStack(alignment: .leading) {
                                    Text(item.displayName ?? "Unknown")
                                        .font(.headline)
                                    if let details = item.details {
                                        Text(details.joined(separator: ", "))
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Media Search")
    }
}

#Preview {
    NavigationStack {
        MediaSearchView()
    }
}
